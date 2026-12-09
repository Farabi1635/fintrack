class AppFont {
  final String family, label, note;
  const AppFont(this.family, this.label, this.note);
}

const kFonts = [
  AppFont('', 'Bawaan sistem', 'Mengikuti font perangkat'),
  AppFont('Poppins', 'Poppins', 'Modern dan membulat'),
  AppFont('Lato', 'Lato', 'Bersih dan netral'),
  AppFont('Atkinson', 'Atkinson Hyperlegible', 'Sangat mudah dibaca'),
];

String fontLabel(String family) =>
    kFonts.firstWhere((f) => f.family == family, orElse: () => kFonts.first).label;
