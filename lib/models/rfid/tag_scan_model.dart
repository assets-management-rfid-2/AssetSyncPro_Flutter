class TagScanModel {
  final String epc;
  int count;
  final int rssi;

  TagScanModel({required this.epc, this.count = 1, required this.rssi});

  factory TagScanModel.fromJson(Map<String, dynamic> json) {
    return TagScanModel(
      epc: json['epc'],
      count: json['count'],
      rssi: json['rssi'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'epc': epc,
      'count': count,
      'rssi': rssi,
    };
  }
}
