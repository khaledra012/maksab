enum ClientFileType {
  billing,
  documents,
  service,
  subService;

  static ClientFileType fromServerString(String value) {
    switch (value) {
      case 'Billing':
        return ClientFileType.billing;
      case 'Documents':
        return ClientFileType.documents;
      case 'Service':
        return ClientFileType.service;
      case 'SubService':
        return ClientFileType.subService;
      default:
        return ClientFileType.billing;
    }
  }

  String toServerString() {
    switch (this) {
      case ClientFileType.billing:
        return 'Billing';
      case ClientFileType.documents:
        return 'Documents';
      case ClientFileType.service:
        return 'Service';
      case ClientFileType.subService:
        return 'SubService';
    }
  }
}
