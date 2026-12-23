
import 'package:material_ui/material_ui.dart';
import '../models/book.dart';
import '../services/storage_service.dart';
import '../models/settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
      final StorageService storageService = StorageService();

  List<Book> books = [];
  bool dailyNotificationsEnabled = false;

  TimeOfDay preferredTime = const TimeOfDay(
    hour: 8,
    minute: 0,
  );

  String lessonSelectionPreference = 'all';

  final Set<String> selectedBookIds = {};

  @override
@override
void initState() {
  super.initState();
  loadBooks();
  loadSettings();
}

Future<void> loadBooks() async {
  final loadedBooks = await storageService.loadBooks();

  if (!mounted) return;

  setState(() {
    books = loadedBooks;
  });
}
Future<void> loadSettings() async {
  final settings = await storageService.loadDailyWisdomSettings();

  if (!mounted) return;

  setState(() {
    dailyNotificationsEnabled = settings.notificationsEnabled;

    preferredTime = TimeOfDay(
      hour: settings.notificationHour,
      minute: settings.notificationMinute,
    );

    lessonSelectionPreference = settings.lessonSelectionPreference;

    selectedBookIds
      ..clear()
      ..addAll(settings.selectedBookIds);
  });
}

Future<void> saveSettings() async {
  final settings = DailyWisdomSettings(
    notificationsEnabled: dailyNotificationsEnabled,
    notificationHour: preferredTime.hour,
    notificationMinute: preferredTime.minute,
    lessonSelectionPreference: lessonSelectionPreference,
    selectedBookIds: selectedBookIds.toList(),
  );

  await storageService.saveDailyWisdomSettings(settings);
}



Widget buildSelectedBooksSection() {
  if (books.isEmpty) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Text(
        'No books available. Add a book to get started.',
        style: TextStyle(
          fontSize: 13,
          color: Color(0xFF77776F),
        ),
      ),
    );
  }

  return Column(
    children: books.map((book) {
      return CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        activeColor: const Color(0xFF788B72),
        title: Text(
          book.title,
          style: const TextStyle(
            color: Color(0xFF30352E),
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          book.author,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF77776F),
          ),
        ),
        value: selectedBookIds.contains(book.id),
        onChanged: (value) async {
        setState(() {
            if (value == true) {
            selectedBookIds.add(book.id);
            } else {
            selectedBookIds.remove(book.id);
            }
        });

        await saveSettings();
        },
      );
    }).toList(),
  );
}
  Future<void> selectPreferredTime() async {
    final TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: preferredTime,
    );

    if (selectedTime != null) {
  setState(() {
    preferredTime = selectedTime;
  });

  await saveSettings();
}
  }

Widget buildFutureSettingsCard({
  required IconData icon,
  required String title,
}) {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF788B72),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF30352E),
            ),
          ),
        ),
        const Text(
          'Coming later',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF77776F),
          ),
        ),
      ],
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F3),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8F3),
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF30352E),
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'Personalise your Memento experience',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF77776F),
                ),
              ),

              const SizedBox(height: 24),

              // Daily Wisdom Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Section Heading
                    const Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFF788B72),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Daily Wisdom',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF30352E),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Notification Switch
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily notifications',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF30352E),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Receive a daily reminder',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF77776F),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Switch(
                          value: dailyNotificationsEnabled,
                          activeThumbColor: const Color(0xFF788B72),
                          onChanged: (value) async {
  setState(() {
    dailyNotificationsEnabled = value;
  });

  await saveSettings();
},
                        ),
                      ],
                    ),

                    const Divider(height: 28),

                    // Preferred Time
                    const Text(
                      'Preferred time',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF30352E),
                      ),
                    ),

                    const SizedBox(height: 10),

                    InkWell(
                      onTap: selectPreferredTime,
                      borderRadius: BorderRadius.circular(12),

                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF8F3),
                          borderRadius: BorderRadius.circular(12),
                        ),

                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              preferredTime.format(context),
                              style: const TextStyle(
                                color: Color(0xFF788B72),
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const Icon(
                              Icons.access_time_rounded,
                              color: Color(0xFF788B72),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Divider(height: 28),

                    // Lesson Selection Preference
                    const Text(
                      'Choose your lessons',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF30352E),
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Which books should Daily Wisdom use?',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF77776F),
                      ),
                    ),

                    const SizedBox(height: 12),

                    RadioGroup<String>(
                    groupValue: lessonSelectionPreference,
                        onChanged: (value) async {
                        if (value != null) {
                            setState(() {
                            lessonSelectionPreference = value;
                            });

                            await saveSettings();
                        }
                        },
                    child: Column(
                        children: [
                        RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            activeColor: const Color(0xFF788B72),
                            title: const Text('All Books'),
                            value: 'all',
                        ),

                        RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            activeColor: const Color(0xFF788B72),
                            title: const Text('Selected Books'),
                            value: 'selected',
                        ),
                        if (lessonSelectionPreference == 'selected')
  Padding(
    padding: const EdgeInsets.only(left: 12, top: 8),
    child: buildSelectedBooksSection(),
  ),

                        ],
                    ),
                    ),
                  ],
                ),
                           ),

              const SizedBox(height: 16),

              // Appearance Section
              buildFutureSettingsCard(
                icon: Icons.palette_outlined,
                title: 'Appearance',
              ),

              const SizedBox(height: 12),

              // About Memento Section
              buildFutureSettingsCard(
                icon: Icons.info_outline,
                title: 'About Memento',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
