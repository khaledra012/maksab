enum FileAction {
  view,
  download,
  json;

  static FileAction fromString(String action) {
    switch (action) {
      case 'View':
        return FileAction.view;
      case 'Download':
        return FileAction.download;
      case 'Json':
        return FileAction.json;
      default:
        return FileAction.view;
    }
  }

  String toServerString() {
    switch (this) {
      case FileAction.view:
        return 'View';
      case FileAction.download:
        return 'Download';
      case FileAction.json:
        return 'Json';
    }
  }
}
