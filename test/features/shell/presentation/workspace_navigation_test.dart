import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/features/operations/presentation/role_workspace_page.dart';

void main() {
  group('administrator navigation groups', () {
    test('every group is one contiguous run', () {
      final groups = adminDestinationGroups;
      final seen = <String>{};
      var lastGroup = '';
      for (final group in groups) {
        if (group == lastGroup) continue;
        expect(
          seen.add(group),
          isTrue,
          reason:
              'The group "$group" is interrupted by another group, so the '
              'shell renders its heading twice. Add a destination beside its '
              'own group rather than at the end of the list.',
        );
        lastGroup = group;
      }
    });

    test('every destination names a group', () {
      expect(adminDestinationGroups, everyElement(isNotEmpty));
    });
  });
}
