part of 'shell_bloc.dart';

// Home is always the first page; the state lists only the module pages after it.
@immutable
sealed class ShellState with Equatable {
  const ShellState({required List<String> moduleIds}) : _moduleIds = moduleIds;

  // Active modules that have a page, in registry order.
  final List<String> _moduleIds;

  List<String> get moduleIds => List.unmodifiable(_moduleIds);

  @override
  List<Object?> get props => [_moduleIds];
}

// Before the first read: Home alone.
final class ShellInitState extends ShellState {
  const ShellInitState() : super(moduleIds: const []);
}

final class ShellPagesChangedState extends ShellState {
  const ShellPagesChangedState({required super.moduleIds});
}
