import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const ModesDemoApp());
}

class ModesDemoApp extends StatelessWidget {
  const ModesDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'url_launcher modes demo',
      theme: ThemeData(useMaterial3: true),
      home: const ModesDemoPage(),
    );
  }
}

class ModesDemoPage extends StatefulWidget {
  const ModesDemoPage({super.key});

  @override
  State<ModesDemoPage> createState() => _ModesDemoPageState();
}

class _ModesDemoPageState extends State<ModesDemoPage> {
  final _controller = TextEditingController(
    text: 'https://example.com/', // ← 試すURLをここで変えてOK
  );

  Future<void> _launch(LaunchMode mode) async {
    final text = _controller.text.trim();
    final uri = Uri.tryParse(text);

    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      _snack('無効なURLです');
      return;
    }

    debugPrint('Launching: $uri with mode=$mode');

    final ok = await launchUrl(uri, mode: mode);
    _snack('mode=$mode → result=$ok');

    if (!ok) {
      debugPrint('launchUrl failed: $uri (mode=$mode)');
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttons = <({String label, LaunchMode mode})>[
      (label: 'platformDefault', mode: LaunchMode.platformDefault),
      (label: 'inAppWebView', mode: LaunchMode.inAppWebView),
      (label: 'inAppBrowserView', mode: LaunchMode.inAppBrowserView),
      (label: 'externalApplication', mode: LaunchMode.externalApplication),
      // 必要なら (label: 'externalNonBrowserApplication', mode: LaunchMode.externalNonBrowserApplication),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('url_launcher: launch modes')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'URL',
                hintText: 'https://example.com/',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: buttons.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final b = buttons[i];
                  return ElevatedButton(
                    onPressed: () => _launch(b.mode),
                    child: Text('open with ${b.label}'),
                  );
                },
              ),
            ),
            const Divider(),
            const Text(
              '期待される挙動（代表例）\n'
                  'iOS: platformDefault / inAppWebView / inAppBrowserView → SFSafariViewController（アプリ内ブラウザ）\n'
                  '     externalApplication → Safariアプリに切替（外部）\n'
                  'Android: platformDefault → 通常は Chrome Custom Tabs（アプリ内ブラウザ）\n'
                  '         inAppBrowserView → Custom Tabs（アプリ内ブラウザ）\n'
                  '         inAppWebView → ネイティブWebView（完全アプリ内）\n'
                  '         externalApplication → Chrome等の外部ブラウザに切替',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
