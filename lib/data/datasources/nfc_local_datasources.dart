import 'dart:async';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';

class NfcLocalDataSource {

  Future<String> readNfcTag() async {
    final availability = await NfcManager.instance.checkAvailability();

    if (availability != NfcAvailability.enabled) {
      return "403";
    }

    final completer = Completer<String>();

    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443},
      onDiscovered: (NfcTag tag) async {

        try {
          final nfcA = NfcAAndroid.from(tag);

          if (nfcA != null) {
            final uid = nfcA.tag.id;

            final hexUid = uid
                .map((e) => e.toRadixString(16).padLeft(2, '0'))
                .join();

            print(hexUid);

            if (!completer.isCompleted) {
              completer.complete(hexUid);
            }
          } else {
            if (!completer.isCompleted) {
              completer.complete("UNKNOWN");
            }
          }

        } catch (e) {
          if (!completer.isCompleted) {
            completer.completeError(e);
          }
        }

        await NfcManager.instance.stopSession();
      },
    );

    return completer.future;   // waits until card is placed
  }
}
