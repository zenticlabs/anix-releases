import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_filter_sheet.dart';
import 'package:flutter/material.dart';

Future<void> showListFilterSheet({
  required BuildContext context,
  required MyListViewModel viewModel,
}) => showMyListFilterSheet(context: context, viewModel: viewModel);
