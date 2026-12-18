import 'package:flutter/material.dart';

import 'core/app_text.dart';
import 'data/quote_repository.dart';
import 'features/intro/logo_intro.dart';
import 'features/quote/quote_controller.dart';
import 'features/quote/quote_screen.dart';

class KotodamaApp extends StatefulWidget {
  const KotodamaApp({super.key, this.repository, this.showIntro = true});

  /// Replaced in tests.
  final QuoteRepository? repository;

  /// Whether the logo intro plays before the first quote.
  final bool showIntro;

  @override
  State<KotodamaApp> createState() => _KotodamaAppState();
}

class _KotodamaAppState extends State<KotodamaApp> {
  late final _controller = QuoteController(
    widget.repository ?? QuoteRepository(),
  );

  late final Future<void> _loaded;
  late bool _introPlaying = widget.showIntro;

  @override
  void initState() {
    super.initState();
    _loaded = _controller.load();
    if (!_introPlaying) _showFirstQuote();
  }

  /// Waits for the quotes, should the intro be over before they have loaded.
  Future<void> _showFirstQuote() async {
    await _loaded;
    _controller.next();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KOTODAMA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: AppText.family),
      home: Stack(
        fit: StackFit.expand,
        children: [
          QuoteScreen(controller: _controller),
          if (_introPlaying)
            LogoIntro(
              onReveal: _showFirstQuote,
              onDone: () => setState(() => _introPlaying = false),
            ),
        ],
      ),
    );
  }
}
