import 'package:anix/domain/models/duo_card_style.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/share_card_kind.dart';
import 'package:anix/domain/utils/duo_card.dart';
import 'package:anix/ui/core/utils/share_card_view_model.dart';

/// The image that shares a comparison.
class DuoCardViewModel extends ShareCardViewModel<DuoCardStyle> {
  DuoCardViewModel({
    required super.repository,
    required DuoComparison comparison,
  }) : card = DuoCard.of(comparison),
       super(kind: ShareCardKind.duo, styles: DuoCardStyle.values);

  final DuoCard card;
}
