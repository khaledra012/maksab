import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/features/home/presentation/cubit/bottom_nav_cubit.dart';
import 'package:tadween/features/home/presentation/widgets/bottom_nav_bar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<BottomNavCubit>();
    return Scaffold(
      body: cubit.screens[cubit.state],
      bottomNavigationBar: BottomNavBar(),
    );
  }
}
