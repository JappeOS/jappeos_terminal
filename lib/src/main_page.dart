//  jappeos_terminal, A terminal emulator for JappeOS, built with Flutter.
//  Copyright (C) 2026  The JappeOS team.
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU Affero General Public License as
//  published by the Free Software Foundation, either version 3 of the
//  License, or (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU Affero General Public License for more details.
//
//  You should have received a copy of the GNU Affero General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.

import 'package:jappeos_terminal/src/terminal_widget.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

class MainPage extends StatefulWidget {
  final String title;

  const MainPage({super.key, required this.title});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  String _title = 'Terminal';
  final List<_Tab> _tabs = [];
  int _focused = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _newTab();
  }

  @override
  void dispose() {
    for (final tab in _tabs) {
      try {tab.dispose();}
      catch (e) {debugPrint("Tab disposal failure: $e");}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _title = _tabs.isNotEmpty ? _tabs[_focused].title : widget.title;
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background
          .withAlpha(((theme.surfaceOpacity ?? 1) * 255).toInt()),
      headers: [
        WindowHeaderBar(
          title: widget.title,
          centerTitle: true,
          backgroundColor: Colors.transparent,
        ),
        Row(
          spacing: 8 * theme.scaling,
          children: [
            Gap(2 * theme.scaling),
            Expanded(
              child: Tabs(
                index: _focused,
                onChanged: (int value) {
                  setState(() {
                    _focused = value;
                    debugPrint("Focused: $_focused");
                  });
                  // IndexedStack excludes hidden children from focus until it rebuilds.
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted || _tabs.isEmpty) return;
                    _tabs[_focused].focusNode.requestFocus();
                  });
                },
                expand: true,
                children: _tabs.map((e) => e.getItem(context)).toList(),
              ),
            ),
            IconButton.outline(
              icon: const Icon(Icons.add),
              density: ButtonDensity.iconDense,
              onPressed: () => _newTab(),
            ),
            Gap(2 * theme.scaling),
          ],
        ),
        Gap(8 * theme.scaling),
      ],
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.background,
        ),
        child: IndexedStack(
          index: _focused,
          children: _tabs.map((e) => e.content).toList(),
        ),
      ),
    );
  }

  void _newTab() {
    setState(() {
      int max = _tabs.fold<int>(0, (previousValue, element) {
        return element.count > previousValue
            ? element.count
            : previousValue;
      });
      _tabs.add(
        _Tab(
          'Terminal ${max + 1}',
          max + 1,
          (t) => TerminalWidget(
            key: GlobalKey(),
            focusNode: t.focusNode,
            onTitleChanged: (p0) => setState(() {
              t.title = p0;
            }),
          ),
          (t) => _closeTab(t),
        ),
      );
      _focused = _tabs.length - 1;
    });
  }

  void _closeTab(_Tab data) {
    data.dispose();
    setState(() => _tabs.remove(data));
    if (_tabs.isEmpty) {
      _newTab();
    }
    if (_focused >= _tabs.length) {
      setState(() => _focused = _tabs.length - 1);
    }
  }
}

class _TabItemContent extends StatefulWidget {
  final String title;
  final void Function()? onClose;

  const _TabItemContent({
    required this.title,
    this.onClose,
  });

  @override
  State<_TabItemContent> createState() => _TabItemContentState();
}

class _TabItemContentState extends State<_TabItemContent> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: theme.typography.base.fontSize!,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: NavigationToolbar(
          middle: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: AnimatedOpacity(
            duration: kDefaultDuration,
            opacity: _hovered ? 1.0 : 0.0,
            child: IconButton.ghost(
              icon: const Icon(Icons.close),
              size: ButtonSize.small,
              density: ButtonDensity.compact,
              onPressed: _hovered ? widget.onClose : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab {
  String title;
  final int count;
  final FocusNode focusNode = FocusNode();
  late final Widget content;
  final Function(_Tab) onClose;

  _Tab(this.title, this.count, Widget Function(_Tab) content, this.onClose) {
    this.content = content(this);
  }

  TabChild getItem(BuildContext context) => TabItem(
    child: _TabItemContent(
      title: title,
      onClose: () => onClose(this),
    ),
  );

  void dispose() {
    focusNode.dispose();
  }

  @override
  String toString() {
    return 'TabData{title: $title, count: $count, content: $content}';
  }
}
