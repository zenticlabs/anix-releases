import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/ui/features/people/view_models/person_detail_view_model.dart';

class StaffDetailViewModel extends PersonDetailViewModel<StaffDetail> {
  StaffDetailViewModel({
    required this._userRepository,
    required super.authViewModel,
    required this.staffId,
  });

  final UserRepository _userRepository;
  final int staffId;

  @override
  Future<StaffDetail> fetch() => _userRepository.getStaffDetail(staffId);

  @override
  StaffDetail withFavourite(StaffDetail detail, {required bool favourite}) =>
      detail.withFavourite(favourite: favourite);

  @override
  Future<void> saveFavourite(StaffDetail detail, {required bool favourite}) =>
      _userRepository.setFavouriteStaff(
        UserStaffFavourite(
          id: detail.id,
          name: detail.name,
          imageUrl: detail.imageUrl,
          siteUrl: detail.siteUrl,
        ),
        favourite: favourite,
      );
}
