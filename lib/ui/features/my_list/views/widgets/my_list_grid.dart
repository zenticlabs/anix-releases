import 'package:anix/ui/features/my_list/views/widgets/my_list_follow.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_look.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Something in the list, built only when it comes on screen: a line of its
/// own, or a cover of the grid. What opens [below] a cover is under the whole
/// line it is in.
typedef MyListItem = ({
  Key key,
  ValueGetter<Widget> child,
  bool isCell,
  Widget? below,
});

/// The titles of the list as covers, some in a line.
class MyListGrid extends StatefulWidget {
  const MyListGrid({super.key, required this.banners, required this.items});

  final List<Widget> banners;
  final List<MyListItem> items;

  @override
  State<MyListGrid> createState() => _MyListGridState();
}

class _MyListGridState extends State<MyListGrid> {
  /// A title keeps its state wherever it goes: to another line, or to the
  /// large place over the grid.
  final Map<Key, GlobalKey> _keys = {};

  static List<Key> _ids(MyListGrid grid) => [
    for (final item in grid.items) item.key,
  ];

  @override
  void didUpdateWidget(MyListGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = _ids(widget);
    if (listEquals(ids, _ids(oldWidget))) return;
    final now = ids.toSet();
    _keys.removeWhere((key, _) => !now.contains(key));
    // The covers after one that left close its place.
    MyListFollow.maybeOf(context)?.slide();
  }

  Widget _row(MyListItem item) => MyListFollow.row(
    key: _keys.putIfAbsent(item.key, GlobalKey.new),
    id: item.key,
    child: item.child(),
  );

  Widget _line(List<MyListItem> cells, int columns) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          MyListGridLook.margin,
          0,
          MyListGridLook.margin,
          MyListGridLook.under,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: MyListGridLook.between,
          children: [
            for (var i = 0; i < columns; i++)
              Expanded(
                child: i < cells.length ? _row(cells[i]) : const SizedBox(),
              ),
          ],
        ),
      ),
      for (final cell in cells) ?cell.below,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final columns = MyListGridLook.columnsOf(MediaQuery.sizeOf(context).width);
    final lines = <WidgetBuilder>[
      for (final banner in widget.banners) (_) => banner,
    ];
    var cells = <MyListItem>[];
    void close() {
      if (cells.isEmpty) return;
      final line = cells;
      lines.add((_) => _line(line, columns));
      cells = [];
    }

    for (final item in widget.items) {
      if (item.isCell) {
        cells.add(item);
        if (cells.length == columns) close();
      } else {
        close();
        lines.add((_) => _row(item));
      }
    }
    close();
    return ListView.builder(
      primary: true,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: lines.length,
      itemBuilder: (context, index) => lines[index](context),
    );
  }
}
