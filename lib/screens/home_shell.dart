import 'package:material_ui/material_ui.dart';

import '../services/history_db.dart';
import '../services/settings_service.dart';
import '../services/share_intent.dart';
import '../state/editor_state.dart';
import '../strings.dart';
import 'create_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  final SettingsService settings;
  final HistoryDb history;
  final EditorState editor;

  const HomeShell({
    super.key,
    required this.settings,
    required this.history,
    required this.editor,
  });

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int _index = 0;
  final GlobalKey<HistoryScreenState> _historyKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    ShareIntent.init((text) {
      widget.editor.setText(text);
      openCreateTab();
    });
  }

  void openCreateTab() {
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _index = 0);
  }

  void _select(int i) {
    setState(() => _index = i);
    if (i == 1) _historyKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          CreateScreen(
            editor: widget.editor,
            settings: widget.settings,
            history: widget.history,
          ),
          HistoryScreen(
            key: _historyKey,
            history: widget.history,
            editor: widget.editor,
            settings: widget.settings,
            onOpen: openCreateTab,
          ),
          SettingsScreen(
            settings: widget.settings,
            editor: widget.editor,
            history: widget.history,
            onLanguageChanged: () {
              setState(() {});
              _historyKey.currentState?.refresh();
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          NavigationDestination(icon: Icon(Icons.qr_code_2), label: S.tabCreate),
          NavigationDestination(icon: Icon(Icons.history), label: S.tabHistory),
          NavigationDestination(icon: Icon(Icons.settings), label: S.tabSettings),
        ],
      ),
    );
  }
}
