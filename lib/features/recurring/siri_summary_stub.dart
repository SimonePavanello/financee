import 'siri_summary.dart';

SiriSummaryWriter createSiriSummaryWriter() => NoSiriSummaryWriter();

/// Dove non c'è Siri (web) il riepilogo non serve.
class NoSiriSummaryWriter implements SiriSummaryWriter {
  @override
  Future<void> write(String json) async {}
}
