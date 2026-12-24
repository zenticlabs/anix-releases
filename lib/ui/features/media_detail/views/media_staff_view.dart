import 'package:anix/domain/models/media_credits.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/media_detail/view_models/media_staff_view_model.dart';
import 'package:anix/ui/features/media_detail/views/widgets/credit_list.dart';
import 'package:anix/ui/features/media_detail/views/widgets/credit_row.dart';
import 'package:anix/ui/features/media_detail/views/widgets/open_person.dart';
import 'package:flutter/material.dart';

/// Everyone who made a title.
class MediaStaffView extends StatelessWidget {
  const MediaStaffView({
    super.key,
    required this.viewModel,
    required this.mediaId,
  });

  final MediaStaffViewModel viewModel;
  final int mediaId;

  @override
  Widget build(BuildContext context) => CreditList<MediaStaffMember>(
    title: context.l10n.staff,
    viewModel: viewModel,
    itemBuilder: (context, person) => CreditRow(
      name: person.name,
      role: person.role,
      imageUrl: person.imageUrl,
      onTap: () => openStaffMember(context, person, mediaId),
    ),
  );
}
