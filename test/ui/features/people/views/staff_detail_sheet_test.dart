import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/people/view_models/staff_detail_view_model.dart';
import 'package:anix/ui/features/people/views/staff_detail_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/pump.dart';

const _onePiece = Media(
  id: 21,
  type: MediaType.anime,
  title: MediaTitle(userPreferred: 'ONE PIECE'),
);

class _StaffRepository extends FakeUserRepository {
  _StaffRepository(this.occupation) : super(FakeMediaRepository());

  final String occupation;

  @override
  Future<StaffDetail> getStaffDetail(int staffId) async => StaffDetail(
    id: staffId,
    name: 'Someone With A Name That Takes Two Lines',
    occupations: [occupation],
    roles: const [
      StaffRole(
        character: UserCharacterFavourite(id: 40, name: 'Luffy'),
        media: _onePiece,
      ),
    ],
    works: const [
      StaffWork(media: _onePiece, roles: ['Original Creator', 'Producer']),
    ],
  );
}

void main() {
  for (final (occupation, isVoiceFirst) in [
    ('Voice Actor', true),
    ('Mangaka', false),
  ]) {
    testWidgets('a $occupation: what they are known for comes first', (
      tester,
    ) async {
      final auth = AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
      addTearDown(auth.dispose);
      final vm = StaffDetailViewModel(
        userRepository: _StaffRepository(occupation),
        authViewModel: auth,
        staffId: 1,
      );
      addTearDown(vm.dispose);
      final opened = <int>[];
      await tester.pumpWidget(
        wrapCardForTest(
          textScale: 1.6,
          child: StaffDetailSheet(
            viewModel: vm,
            person: const UserStaffFavourite(id: 1, name: 'Someone'),
            onSelectMedia: (_) {},
            onSelectCharacter: (character) => opened.add(character.id),
            onOpenLink: (_) {},
            onOpenSite: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(occupation), findsOneWidget);
      expect(find.text('Original Creator, Producer'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Voice roles')).dy <
            tester.getTopLeft(find.text('Main works')).dy,
        isVoiceFirst,
      );
      await tester.ensureVisible(find.text('Luffy'));
      await tester.tap(find.text('Luffy'));
      expect(opened, [40]);
      expect(tester.takeException(), isNull);
    });
  }
}
