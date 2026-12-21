import 'package:material_ui/material_ui.dart';

/// Creates a view model once, hands it to [builder] and disposes it when
/// this widget leaves the tree. Keeps screens free of lifecycle code.
class ViewModelScope<T extends ChangeNotifier> extends StatefulWidget {
  const ViewModelScope({
    super.key,
    required this.create,
    required this.builder,
  });

  final T Function() create;
  final Widget Function(BuildContext context, T viewModel) builder;

  @override
  State<ViewModelScope<T>> createState() => _ViewModelScopeState<T>();
}

class _ViewModelScopeState<T extends ChangeNotifier>
    extends State<ViewModelScope<T>> {
  late final T _viewModel = widget.create();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _viewModel);
}
