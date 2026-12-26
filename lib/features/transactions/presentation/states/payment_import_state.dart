import 'package:coinsole/features/transactions/application/services/payment_image_service.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';

/// Satu gambar di sheet hasil scan beserta pilihan pengguna.
class ImportImage {
  const ImportImage({
    required this.id,
    required this.path,
    required this.result,
    this.accountId,
    this.totalOnly = false,
  });

  final int id;

  /// Salinan sementara; ada selama sheet hasil terbuka.
  final String path;
  final ImageReadResult result;
  final int? accountId;
  final bool totalOnly;

  List<ImportedItem> get entries => result.entries(totalOnly: totalOnly);

  ImportImage copyWith({int? accountId, bool? totalOnly}) => ImportImage(
    id: id,
    path: path,
    result: result,
    accountId: accountId ?? this.accountId,
    totalOnly: totalOnly ?? this.totalOnly,
  );
}

class PaymentImportState {
  const PaymentImportState({
    required this.today,
    this.total = 0,
    this.current = 0,
    this.images,
    this.recorded = const {},
  });

  final DateTime today;

  /// Jumlah gambar yang dipilih dan nomor gambar yang sedang dibaca.
  final int total;
  final int current;

  /// Null selama gambar masih dibaca.
  final List<ImportImage>? images;

  /// Nominal per tanggal yang sudah tercatat, untuk penanda dobel.
  final Map<String, Set<double>> recorded;

  int get lineCount =>
      (images ?? const []).fold(0, (sum, i) => sum + i.entries.length);

  /// ID gambar yang mungkin sudah tercatat atau kembar dengan gambar lain.
  Set<int> get duplicateIds {
    final list = images ?? const <ImportImage>[];
    return {
      for (final i in findDuplicates(
        [for (final image in list) image.result],
        recorded: recorded,
        today: today,
      ))
        list[i].id,
    };
  }

  PaymentImportState copyWith({
    int? current,
    List<ImportImage>? images,
    Map<String, Set<double>>? recorded,
  }) => PaymentImportState(
    today: today,
    total: total,
    current: current ?? this.current,
    images: images ?? this.images,
    recorded: recorded ?? this.recorded,
  );
}
