enum DocumentType { folder, pdf, image, doc }

class DocumentItem {
  final String name;
  final DocumentType type;
  final String? size;
  final String? date;

  DocumentItem({required this.name, required this.type, this.size, this.date});
}
