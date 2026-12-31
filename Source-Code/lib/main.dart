import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Friendly fallback UI for unexpected widget build errors in production.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFF07080D),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.error_outline_rounded, color: Color(0xFFFCA5A5), size: 42),
              SizedBox(height: 12),
              Text(
                'Something went wrong.',
                style: TextStyle(color: Color(0xFFF5F7FF), fontSize: 18, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 6),
              Text(
                'Please navigate back and try again.',
                style: TextStyle(color: Color(0xFF9AA3BA), fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  };

  runApp(const PlayviaApp());
}
