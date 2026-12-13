import 'package:flutter_riverpod/legacy.dart';

enum AppRoute { quest, reminder, calendar }

enum SubPage { alarmSettings, timeWheel, schedule }

class NavState {
  const NavState({this.route = AppRoute.quest, this.stack = const []});

  final AppRoute route;
  final List<SubPage> stack;

  bool get isSubPage => stack.isNotEmpty;
  SubPage? get top => stack.isEmpty ? null : stack.last;

  NavState copyWith({AppRoute? route, List<SubPage>? stack}) => NavState(
        route: route ?? this.route,
        stack: stack ?? this.stack,
      );
}

class NavigationNotifier extends StateNotifier<NavState> {
  NavigationNotifier() : super(const NavState());

  void goTo(AppRoute route) => state = NavState(route: route);

  void push(SubPage page) =>
      state = state.copyWith(stack: [...state.stack, page]);

  void pop() {
    if (state.stack.isEmpty) return;
    state = state.copyWith(
      stack: state.stack.sublist(0, state.stack.length - 1),
    );
  }
}

final navigationProvider =
    StateNotifierProvider<NavigationNotifier, NavState>(
  (ref) => NavigationNotifier(),
);

final sidebarOpenProvider = StateProvider<bool>((ref) => false);