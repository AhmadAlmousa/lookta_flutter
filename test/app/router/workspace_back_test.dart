import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta/features/operations/presentation/role_workspace_page.dart';
import 'package:material_ui/material_ui.dart';

/// Back must never close Lookta from a workspace record page.
///
/// `GoRouterDelegate.popRoute` answers `false` when no route on any navigator
/// is willing to handle the gesture, and Android reads that `false` as "there
/// is nowhere to go, close the app". So the assertion throughout is on
/// `popRoute()` itself: it is the exact question the platform asks, and a
/// weaker proxy — that a back button exists, that a location changed — would
/// have passed against the broken code.
///
/// The regression this pins: the six record pages were declared outside the
/// shell with no `PopScope`, on the assumption they had been `push`ed.
/// `/curator/new` is also a *rail* destination, and the rail navigates with
/// `context.go`, which replaces the root stack — so reaching it the ordinary
/// way guaranteed a stack of one, and back closed the app.
///
/// This drives a two-route router rather than the whole application. Booting
/// `LooktaApp` was the first attempt and it took over eight minutes on this
/// checkout without ever reaching a verdict: every workspace page holds a
/// progress indicator that never settles. The mechanism under test is
/// [WorkspaceRecordScope], so that is what is mounted.
void main() {
  testWidgets('a record reached with go still answers back itself', (
    tester,
  ) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    // `go`, not `push` — the rail's own verb, and the one that leaves nothing
    // underneath.
    router.go('/curator/new');
    await tester.pumpAndSettle();
    check(
      find.text('record'),
      because: 'the record page is showing',
    ).has('matches', (it) => it.evaluate().length).equals(1);

    check(
      because:
          'a stranded record page must answer back, not hand it to Android',
      await router.routerDelegate.popRoute(),
    ).isTrue;
    await tester.pumpAndSettle();

    // Answering is not enough: it has to land on the list it belongs to.
    check(
      find.text('list'),
      because: 'back fell back to the parent list',
    ).has('matches', (it) => it.evaluate().length).equals(1);
  });

  testWidgets('a pushed record pops its real stack instead', (tester) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.go('/curator/products');
    await tester.pumpAndSettle();
    router.push('/curator/new');
    await tester.pumpAndSettle();

    check(
      because: 'a real stack is popped rather than replaced',
      await router.routerDelegate.popRoute(),
    ).isTrue;
    await tester.pumpAndSettle();

    check(
      find.text('list'),
    ).has('matches', (it) => it.evaluate().length).equals(1);
  });

  testWidgets('the scope stands in front of whatever a gate renders', (
    tester,
  ) async {
    // The scope wraps the role check rather than sitting inside the workspace,
    // so it has to answer while something else entirely is on screen — which
    // is what the gate does for as long as the server takes to decide.
    final router = GoRouter(
      initialLocation: '/curator/new',
      routes: [
        GoRoute(
          path: '/curator/products',
          builder: (context, state) => const _Page('list'),
        ),
        GoRoute(
          path: '/curator/new',
          builder: (context, state) => const WorkspaceRecordScope(
            fallback: '/curator/products',
            child: _Page('checking access'),
          ),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    check(
      because: 'back during a role check must not close the app',
      await router.routerDelegate.popRoute(),
    ).isTrue;
    await tester.pumpAndSettle();
    check(
      find.text('list'),
    ).has('matches', (it) => it.evaluate().length).equals(1);
  });
}

GoRouter _router() => GoRouter(
  initialLocation: '/curator/products',
  routes: [
    GoRoute(
      path: '/curator/products',
      builder: (context, state) => const _Page('list'),
    ),
    GoRoute(
      path: '/curator/new',
      builder: (context, state) => const WorkspaceRecordScope(
        fallback: '/curator/products',
        child: _Page('record'),
      ),
    ),
  ],
);

class _Page extends StatelessWidget {
  const _Page(this.label);

  final String label;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(label)));
}
