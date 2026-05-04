import 'dart:io';

void main() {
  final sourceFile = File(r'C:\Users\moh25\.gemini\antigravity\brain\b7e6b29d-497a-4802-805d-ec4ddc7169e7\dental_ai_app_logo_1777898831129.png');
  final destFile = File(r'assets\images\app_logo.png');

  try {
    sourceFile.copySync(destFile.path);
    print('Logo copied successfully to ${destFile.path}');
  } catch (e) {
    print('Failed to copy logo: $e');
  }
}
