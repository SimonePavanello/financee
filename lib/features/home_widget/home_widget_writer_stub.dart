import 'home_widget_sync.dart';

HomeWidgetWriter createHomeWidgetWriter() => NoHomeWidgetWriter();

/// Dove non ci sono widget (web) non serve scrivere nulla.
class NoHomeWidgetWriter implements HomeWidgetWriter {
  @override
  Future<void> write(String json) async {}
}
