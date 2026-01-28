import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/widgets/app_error_widget.dart';
import 'package:tadween/core/widgets/app_spacer.dart';
import 'package:tadween/features/home/presentation/cubit/home_data/home_cubit.dart';
import 'package:tadween/features/home/presentation/widgets/app_drawer.dart';
import 'package:tadween/features/home/presentation/widgets/joined_chats_card.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';
import '../widgets/subscription_status_card.dart';
import '../widgets/welcome_card.dart';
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
                  vertical: 8.sp,
                ),
                child: Column(
                  children: [
                    SubscriptionStatusCard(
                      startedOn: subscription.startedAt,
                      expiresOn: subscription.expiresAt,
                      isActive: subscription.isActive,
                    ),
                    AppSpacer(heightRatio: 1),
                    WelcomeCard(customerName: client.name),
                    AppSpacer(heightRatio: 1),
                    JoinedChatsCard(joinedChats: homeData.joinedChats),
                    AppSpacer(heightRatio: 1),
                    UserInfoSection(
                      user: UserInfoModel(
                        name: client.name,
                        email: client.email,
                        country: client.country,
                        phone: client.phoneNumber,
                        businessField: client.nitch?.nitchName,
                        companyType: client.type,
                      ),
                    ),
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
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
      child: Column(
        children: [
          SubscriptionStatusCard(
            startedOn: '...',
            expiresOn: '...',
            isActive: false,
            isLoading: true,
          ),
          AppSpacer(heightRatio: 1),

          const WelcomeCard(customerName: '...'),
          AppSpacer(heightRatio: 1),

          JoinedChatsCard(joinedChats: 0),
          AppSpacer(heightRatio: 1),

          UserInfoSection(
            user: UserInfoModel(
              name: '...',
              email: '...',
              country: '...',
              phone: '...',
              businessField: '...',
              companyType: '...',
            ),
          ),
        ],
      ),
    );
  }
}
