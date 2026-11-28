import 'package:url_launcher/url_launcher.dart';

class PhoneActions {
  static Future<String?> handleCommand(String text) async {
    final lower = text.toLowerCase();

    if (lower.contains("youtube kholo") || lower.contains("open youtube")) {
      final uri = Uri.parse("https://www.youtube.com");
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return "YouTube khol rahi hoon...";
    }

    if (lower.contains("whatsapp")) {
      final uri = Uri.parse("https://wa.me/");
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return "WhatsApp open kar rahi hoon...";
    }

    if (lower.contains("call karo") || lower.contains("call someone")) {
      final uri = Uri.parse("tel:");
      await launchUrl(uri);
      return "Dialer khol diya hai.";
    }

    return null;
  }
}
