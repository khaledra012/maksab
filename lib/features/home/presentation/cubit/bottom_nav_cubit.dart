import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/features/billing/presentation/pages/billing_and_invoice_screen.dart';
import 'package:tadween/features/chat/presentation/pages/all_rooms_screen.dart';
import 'package:tadween/features/document/presentation/pages/document_screen.dart';
import 'package:tadween/features/home/presentation/pages/home_screen.dart';
import 'package:tadween/features/included_service/presentation/pages/included_service_screen.dart';
import 'package:tadween/features/reports/presentation/pages/reports_screen.dart';
import 'package:tadween/features/manual_reports/presentation/pages/manual_reports_screen.dart';

@LazySingleton()
class BottomNavCubit extends Cubit<int> {
  BottomNavCubit() : super(0);
  void changeIndex(int index) {
    emit(index);
  }

  final List<Widget> screens = [
    HomeScreen(),
    AllRoomsScreen(),
    BillingAndInvoiceScreen(),
    DocumentsScreen(),
    IncludedServicesScreen(),
    ReportsScreen(),
    ManualReportsScreen(),
  ];
}
