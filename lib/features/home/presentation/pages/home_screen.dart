import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/widgets/app_error_widget.dart';
import 'package:maksab/core/widgets/app_spacer.dart';
import 'package:maksab/features/home/presentation/cubit/home_data/home_cubit.dart';
import 'package:maksab/features/home/presentation/widgets/app_drawer.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';
import '../widgets/modern_hero_section.dart';
import '../widgets/modern_stats_grid.dart';
import '../widgets/modern_subscription_card.dart';
import '../widgets/modern_user_profile_card.dart';
import '../widgets/user_info_section.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeCubit>(
      create: (_) => sl<HomeCubit>()..getHomeData(),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const AppDrawer(),
        appBar: AppBar(
          title: Text(LocaleKeys.home.tr()),
          elevation: 0,
          leading: IconButton(
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: const Icon(Icons.menu),
          ),
        ),
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeDataLoading) {
              return const Center(child: HomeScreenLoading());
            }

            if (state is HomeDataError) {
              return Center(
                child: AppErrorWidget(
                  errorMessage: state.message,
                  onRetry: () => context.read<HomeCubit>().getHomeData(),
                ),
              );
            }

            if (state is HomeDataSuccess) {
              final homeData = state.homeResponse.data;
              final client = homeData.client;
              final subscription = homeData.subScription;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 12.sp,
                ),
                child: Column(
                  children: [
                    ModernHeroSection(customerName: client.name),
                    const AppSpacer(heightRatio: 1.2),
                    ModernStatsGrid(
                      joinedChats: homeData.joinedChats,
                      isSubscriptionActive: subscription.isActive,
                    ),
                    const AppSpacer(heightRatio: 1),
                    ModernSubscriptionCard(
                      startedOn: subscription.startedAt,
                      expiresOn: subscription.expiresAt,
                      isActive: subscription.isActive,
                    ),
                    const AppSpacer(heightRatio: 1),
                    ModernUserProfileCard(
                      user: UserInfoModel(
                        name: client.name,
                        email: client.email,
                        country: client.country ?? '',
                        phone: client.phoneNumber,
                        businessField: client.nitch?.nitchName,
                        companyType: client.type,
                      ),
                    ),
                    const AppSpacer(heightRatio: 1),
                  ],
                ),
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}

class HomeScreenLoading extends StatelessWidget {
  const HomeScreenLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
      child: Column(
        children: [
          const ModernHeroSection(customerName: '...'),
          const AppSpacer(heightRatio: 1.5),
          const ModernStatsGrid(joinedChats: 0, isSubscriptionActive: false),
          const AppSpacer(heightRatio: 1.5),
          const ModernSubscriptionCard(
            startedOn: '...',
            expiresOn: '...',
            isActive: false,
            isLoading: true,
          ),
          const AppSpacer(heightRatio: 1.5),
          ModernUserProfileCard(
            user: UserInfoModel(
              name: '...',
              email: '...',
              country: '...',
              phone: '...',
              businessField: '...',
              companyType: '...',
            ),
          ),
          const AppSpacer(heightRatio: 1),
        ],
      ),
    );
  }
}
