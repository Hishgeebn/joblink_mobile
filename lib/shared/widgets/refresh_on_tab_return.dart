import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Calls [onReturn] each time the app comes back to [path]: the user switches
/// back to this tab of the shell, or pops a page pushed on top of it.
///
/// Tabs live in an IndexedStack and keep their state, so without this a list
/// changed elsewhere (a job saved from the search, a new notification) stays
/// stale until pulled to refresh.
class RefreshOnTabReturn extends StatefulWidget {
  const RefreshOnTabReturn({
    super.key,
    required this.path,
    required this.onReturn,
    required this.child,
  });

  final String path;
  final VoidCallback onReturn;
  final Widget child;

  @override
  State<RefreshOnTabReturn> createState() => _RefreshOnTabReturnState();
}

class _RefreshOnTabReturnState extends State<RefreshOnTabReturn> {
  GoRouterDelegate? _delegate;
  bool _here = true;

  bool get _atPath => _delegate?.currentConfiguration.uri.path == widget.path;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final delegate = GoRouter.of(context).routerDelegate;
    if (delegate == _delegate) return;
    _delegate?.removeListener(_changed);
    _delegate = delegate..addListener(_changed);
    _here = _atPath;
  }

  void _changed() {
    final here = _atPath;
    if (here && !_here) widget.onReturn();
    _here = here;
  }

  @override
  void dispose() {
    _delegate?.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
