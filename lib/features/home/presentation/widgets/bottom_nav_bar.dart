import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:maksab/features/home/presentation/cubit/bottom_nav_cubit.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocBuilder<BottomNavCubit, int>(
      builder: (context, currentIndex) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.only(
              bottom: 10,
              left: 8,
              right: 8,
              top: 4,
            ),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.r),
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                currentIndex: currentIndex,
                backgroundColor: Colors.transparent,
                elevation: 0,
                selectedItemColor: Theme.of(context).primaryColor,
                unselectedItemColor: theme.brightness == Brightness.dark
                    ? Colors.grey[400]
                    : Colors.grey[600],
                showUnselectedLabels: true,
                selectedFontSize: 7.sp,
                unselectedFontSize: 7.sp,
                onTap: (index) =>
                    context.read<BottomNavCubit>().changeIndex(index),
                items: [
                  _buildItem(
                    icon: FontAwesomeIcons.houseChimney,
                    label: LocaleKeys.home.tr(),
                    isActive: currentIndex == 0,
                    colorScheme: colorScheme,
                  ),
                  _buildItem(
                    icon: FontAwesomeIcons.solidMessage,
                    label: LocaleKeys.chats.tr(),
                    isActive: currentIndex == 1,
                    colorScheme: colorScheme,
                  ),
                  _buildItem(
                    icon: FontAwesomeIcons.fileInvoiceDollar,
                    label: LocaleKeys.invoices.tr(),
                    isActive: currentIndex == 2,
                    colorScheme: colorScheme,
                  ),
                  _buildItem(
                    icon: FontAwesomeIcons.fileArrowDown,
                    label: LocaleKeys.documents.tr(),
                    isActive: currentIndex == 3,
                    colorScheme: colorScheme,
                  ),
                  _buildItem(
                    icon: Icons.miscellaneous_services_rounded,
                    label: LocaleKeys.services.tr(),
                    isActive: currentIndex == 4,
                    colorScheme: colorScheme,
                  ),
                  // _buildItem(
                  //   icon: FontAwesomeIcons.chartSimple,
                  //   label: LocaleKeys.reports_nav.tr(),
                  //   isActive: currentIndex == 5,
                  //   colorScheme: colorScheme,
                  // ),
                  _buildItem(
                    icon: FontAwesomeIcons.fileContract,
                    label: LocaleKeys.manual_reports_title.tr(),
                    isActive: currentIndex == 6,
                    colorScheme: colorScheme,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  BottomNavigationBarItem _buildItem({
    required dynamic icon,
    required String label,
    required bool isActive,
    required ColorScheme colorScheme,
  }) {
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        margin: const EdgeInsets.all(2),
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isActive
              ? colorScheme.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: icon is FaIconData
            ? FaIcon(
                icon,
                size: isActive ? 22 : 18,
                color: isActive
                    ? colorScheme.primary
                    : colorScheme.onSurface.withValues(alpha: 0.6),
              )
            : Icon(
                icon as IconData,
                size: isActive ? 22 : 18,
                color: isActive
                    ? colorScheme.primary
                    : colorScheme.onSurface.withValues(alpha: 0.6),
              ),
      ),
      tooltip: label,
      label: label,
    );
  }
}
