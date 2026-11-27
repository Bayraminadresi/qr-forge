enum ExportFormat {
  png('PNG', 'png', 'image/png'),
  jpg('JPG', 'jpg', 'image/jpeg'),
  svg('SVG', 'svg', 'image/svg+xml');

  final String label;
  final String ext;
  final String mime;

  const ExportFormat(this.label, this.ext, this.mime);

  bool get isRaster => this != ExportFormat.svg;

  static ExportFormat fromName(String? name) {
    for (final f in ExportFormat.values) {
      if (f.name == name) return f;
    }
    return ExportFormat.png;
  }
}
