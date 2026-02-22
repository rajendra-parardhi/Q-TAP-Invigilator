import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qtap_attandance/presentation/bloc/attandance_bloc.dart';
import 'package:qtap_attandance/presentation/bloc/attandance_state.dart';
import 'package:qtap_attandance/presentation/screens/attendance_success_screen.dart';
import 'package:qtap_attandance/presentation/screens/invalid_card_screen.dart';

class AttendanceListener extends StatelessWidget {
  final Widget child;
  final VoidCallback onRestartScan;

  const AttendanceListener({
    super.key,
    required this.child,
    required this.onRestartScan,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<AttendanceBloc, AttendanceState>(
      listener: (context, state) {
        // ================= LOADING =================
        if (state is AttendanceLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()),
          );
        }
        // ================= SUCCESS =================
        else if (state is AttendanceSuccess) {
          if (Navigator.of(context, rootNavigator: true).canPop()) {
            Navigator.of(context, rootNavigator: true).pop();
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;

            Navigator.of(context, rootNavigator: true)
                .push(MaterialPageRoute(builder: (_) =>  AttendanceSuccessScreen(student: state.student)))
                .then((_) {
              onRestartScan();
            });
          });

         /* Navigator.of(context, rootNavigator: true)
              .push(
                MaterialPageRoute(
                  builder: (_) =>
                      AttendanceSuccessScreen(student: state.student),
                ),
              )
              .then((_) {
                onRestartScan();
              });*/
        }
        // ================= FAILURE =================
        else if (state is AttendanceFailure) {
          if (Navigator.of(context, rootNavigator: true).canPop()) {
            Navigator.of(context, rootNavigator: true).pop();
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;

            Navigator.of(context, rootNavigator: true)
                .push(MaterialPageRoute(builder: (_) => InvalidCardScreen()))
                .then((_) {
                  onRestartScan();
                });
          });
        }
      },
      child: child,
    );
  }
}
