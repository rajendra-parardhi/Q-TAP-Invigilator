

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qtap_attandance/core/constants/app_colors.dart';
import 'package:qtap_attandance/core/di/injection_container.dart';
import 'package:qtap_attandance/data/datasources/nfc_local_datasources.dart';
import 'package:qtap_attandance/presentation/bloc/auth/auth_bloc.dart';
import 'package:qtap_attandance/presentation/bloc/auth/auth_event.dart';
import 'package:qtap_attandance/presentation/bloc/auth/auth_state.dart';
import 'package:qtap_attandance/presentation/screens/auth_success_screen.dart';

class NfcTapWidget extends StatefulWidget {
  const NfcTapWidget({super.key});

  @override
  State<NfcTapWidget> createState() => _NfcTapWidgetState();
}

class _NfcTapWidgetState extends State<NfcTapWidget> {

  bool _isAuthenticating = false;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();

    // Start NFC AFTER first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScan();
    });
  }

  Future<void> _startScan() async {
    /* comment the below bloc if testing without NFC Device*/
    if (_isScanning) return;

    _isScanning = true;

    final nfcSource = sl<NfcLocalDataSource>();

    final tagId = await nfcSource.readNfcTag();

    if (!mounted) return;

    _isScanning = false;

    setState(() {
      _isAuthenticating = true;
    });
    /*-------------------------------------------*/
    /* Uncomment the below line if testing without NFC device*/
    // final tagId  ="52fe0701";//or "dffc9bda"
    /*-------------------------------------------*/
    context.read<AuthBloc>().add(
      AuthenticateInvigilator(tagId) as AuthEvent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {

        if (state is AuthSuccess) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AuthSuccessScreen(
                invigilator: state.invigilator,
              ),
            ),
          );
        }

        else if (state is AuthFailure) {

          setState(() {
            _isAuthenticating = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red,
              content: Text(state.message),
            ),
          );


          Future.delayed(const Duration(milliseconds:100), () {
            if (mounted) {
              _startScan();
            }
          });
        }
      },
      builder: (context, state) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 160,
              width: 160,
              decoration: BoxDecoration(
                color: AppColors.primaryMaroon.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),

            _isAuthenticating
                ? const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.primaryMaroon,
              ),
            )
                : const Icon(
              Icons.contactless_rounded,
              size: 130,
              color: AppColors.primaryMaroon,
            ),
          ],
        );
      },
    );
  }
}
