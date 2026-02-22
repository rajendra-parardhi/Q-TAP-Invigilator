import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qtap_attandance/domain/entities/invigilator.dart';
import 'package:qtap_attandance/presentation/bloc/attandance_bloc.dart';
import 'package:qtap_attandance/presentation/bloc/attandance_event.dart';
import 'package:qtap_attandance/presentation/widgets/attandance_listner.dart';
import '../../core/di/injection_container.dart';
import '../../data/datasources/nfc_local_datasources.dart';
import '../screens/attandance_home_screen.dart';

class AttendanceHomeScreen extends StatefulWidget {
  final Invigilator invigilator;

  const AttendanceHomeScreen({
    super.key,
    required this.invigilator,
  });

  @override
  State<AttendanceHomeScreen> createState() =>
      _AttendanceHomeScreenState();
}

class _AttendanceHomeScreenState
    extends State<AttendanceHomeScreen> {

  bool _isScanning = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScan();
    });
  }

  Map<String, dynamic> _buildRequestBody() {
    return {
      "exam_date": widget.invigilator.date,
      "start_time": widget.invigilator.startTime,
      "end_time": widget.invigilator.endTime,
      "venue_id": widget.invigilator.venueName,
      "hall_id": widget.invigilator.hallId,
      "floor": widget.invigilator.floor,
      "invigilator_qid":
      widget.invigilator.invigilatorQid,
    };
  }



  Future<void> _startScan() async {
    if (_isScanning) return;

    _isScanning = true;

    try {
      final nfcSource = sl<NfcLocalDataSource>();

      final tagId = await nfcSource.readNfcTag();

      if (!mounted) return;

      context.read<AttendanceBloc>().add(
        MarkStudentByTagEvent(
          tagId,
          _buildRequestBody(),
        ),
      );
    } catch (e) {
      debugPrint("NFC error: $e");
    } finally {
      _isScanning = false;
    }
  }

  void _restartScanWithDelay() {
    Future.delayed(const Duration(seconds: 100), () {
      if (mounted) {
        _startScan();
      }
    });
  }

  void _onManualSubmit(String studentId) {
    context.read<AttendanceBloc>().add(
      MarkStudentManualEvent(
        studentId,
        _buildRequestBody(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AttendanceListener(
      onRestartScan: _restartScanWithDelay,
      child: AttendanceHomeView(
        avgTime: widget.invigilator.avgTime,
        invigilator: widget.invigilator,
        onTapCard: () {}, // NFC auto
        onManualSubmit: _onManualSubmit,
      ),
    );
  }
}
