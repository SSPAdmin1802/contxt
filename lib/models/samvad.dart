class Samvad {
  final List samvadBtn;
  final List samvada;
  final String isAnonymus;

  Samvad(
      {required this.samvadBtn,
      required this.samvada,
      required this.isAnonymus});

  factory Samvad.fromMap(Map<String, dynamic> data) {
    return Samvad(
      samvadBtn: List.from(data['samvadBtn'] ?? []),
      samvada: List.from(data['samvada'] ?? []),
      isAnonymus: data['isAnonymus'],
    );
  }
}
