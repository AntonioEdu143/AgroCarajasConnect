import 'package:flutter/foundation.dart';

import 'offer_store.dart';

class OfferEditorViewModel extends ChangeNotifier {
  OfferEditorViewModel(this.store);

  final OfferStore store;
  bool saving = false;
  bool saved = false;
  String? error;

  Future<bool> save(OfferDraft draft) async {
    saving = true;
    saved = false;
    error = null;
    notifyListeners();
    try {
      await store.save(draft);
      saved = true;
      return true;
    } catch (_) {
      error = 'A oferta não foi salva. Verifique os dados e tente novamente.';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
