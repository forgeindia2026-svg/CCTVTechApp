// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:js' as js;

void playWebIncomingRing() {
  try {
    js.context['skToneGenerator']?.callMethod('playIncomingRing');
  } catch (_) {}
}

void playWebOutgoingRing() {
  try {
    js.context['skToneGenerator']?.callMethod('playOutgoingRing');
  } catch (_) {}
}

void stopWebRing() {
  try {
    js.context['skToneGenerator']?.callMethod('stop');
  } catch (_) {}
}
