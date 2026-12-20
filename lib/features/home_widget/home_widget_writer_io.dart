import 'dart:io';

import 'package:home_widget/home_widget.dart';

import 'home_widget_sync.dart';
import 'home_widget_writer_stub.dart';

/// App Group condiviso tra l'app iOS e l'estensione del widget.
const kWidgetAppGroup = 'group.com.financee.app';

/// Chiave del riepilogo nei dati condivisi con il widget.
const kWidgetSummaryKey = 'summary';

HomeWidgetWriter createHomeWidgetWriter() =>
    Platform.isIOS || Platform.isAndroid
    ? PluginHomeWidgetWriter()
    : NoHomeWidgetWriter();

/// Salva il riepilogo con home_widget: su iOS in UserDefaults dell'App
/// Group, su Android nelle SharedPreferences del plugin. Poi chiede al
/// sistema di ridisegnare il widget.
class PluginHomeWidgetWriter implements HomeWidgetWriter {
  bool _groupSet = false;

  @override
  Future<void> write(String json) async {
    if (Platform.isIOS && !_groupSet) {
      await HomeWidget.setAppGroupId(kWidgetAppGroup);
      _groupSet = true;
    }
    await HomeWidget.saveWidgetData<String>(kWidgetSummaryKey, json);
    await HomeWidget.updateWidget(
      iOSName: 'FinanceeWidget',
      qualifiedAndroidName: 'com.financee.app.FinanceeWidgetProvider',
    );
  }
}
