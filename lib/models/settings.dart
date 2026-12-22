
class DailyWisdomSettings {
  final bool notificationsEnabled;
  final int notificationHour;
  final int notificationMinute;
  final String lessonSelectionPreference;
  final List<String> selectedBookIds;

  const DailyWisdomSettings({
    this.notificationsEnabled = false,
    this.notificationHour = 8,
    this.notificationMinute = 0,
    this.lessonSelectionPreference = 'all',
    this.selectedBookIds = const [],
  });
}
