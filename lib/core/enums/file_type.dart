enum FileType {
  img,
  pdf,
  doc,
  docx,
  xls,
  xlsx,
  video,
  audio,
  other;

  static FileType fromString(String val) {
    switch (val.toLowerCase()) {
      case 'img':
      case 'image':
        return FileType.img;
      case 'pdf':
        return FileType.pdf;
      case 'doc':
        return FileType.doc;
      case 'docx':
        return FileType.docx;
      case 'xls':
        return FileType.xls;
      case 'xlsx':
        return FileType.xlsx;
      case 'video':
        return FileType.video;
      case 'audio':
        return FileType.audio;
      default:
        return FileType.other;
    }
  }

  static FileType fromMimeType(String? mimeType) {
    if (mimeType == null) return FileType.other;
    final mime = mimeType.toLowerCase();
    if (mime.startsWith('image/')) return FileType.img;
    if (mime == 'application/pdf') return FileType.pdf;
    if (mime == 'application/msword' ||
        mime ==
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document') {
      return mime.contains('openxml') ? FileType.docx : FileType.doc;
    }
    if (mime == 'application/vnd.ms-excel' ||
        mime ==
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet') {
      return mime.contains('openxml') ? FileType.xlsx : FileType.xls;
    }
    if (mime.startsWith('video/')) return FileType.video;
    if (mime.startsWith('audio/')) return FileType.audio;
    return FileType.other;
  }

  static FileType fromExtension(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
      case 'svg':
        return FileType.img;
      case 'pdf':
        return FileType.pdf;
      case 'doc':
        return FileType.doc;
      case 'docx':
        return FileType.docx;
      case 'xls':
        return FileType.xls;
      case 'xlsx':
        return FileType.xlsx;
      case 'mp4':
      case 'avi':
      case 'mov':
      case 'wmv':
      case 'flv':
      case 'mkv':
      case 'webm':
        return FileType.video;
      case 'mp3':
      case 'wav':
      case 'ogg':
      case 'aac':
      case 'm4a':
      case 'flac':
        return FileType.audio;
      default:
        return FileType.other;
    }
  }

  String toServerString() {
    switch (this) {
      case FileType.img:
        return 'img';
      case FileType.pdf:
        return 'pdf';
      case FileType.doc:
        return 'doc';
      case FileType.docx:
        return 'docx';
      case FileType.xls:
        return 'xls';
      case FileType.xlsx:
        return 'xlsx';
      case FileType.video:
        return 'video';
      case FileType.audio:
        return 'audio';
      case FileType.other:
        return 'other';
    }
  }

  bool get isViewable {
    return this == FileType.img ||
        this == FileType.pdf ||
        this == FileType.video;
  }
}
