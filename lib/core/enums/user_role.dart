enum UserSectionEnum {
  accountManager,
  technical,
  sales,
  accounts;

  static UserSectionEnum fromServerString(String name) {
    switch (name) {
      case 'AccountManager':
        return UserSectionEnum.accountManager;
      case 'Technical':
        return UserSectionEnum.technical;
      case 'Sales':
        return UserSectionEnum.sales;
      case 'Accounts':
        return UserSectionEnum.accounts;
      default:
        throw ArgumentError('Invalid user section: $name');
    }
  }

  String toServerString() {
    switch (this) {
      case UserSectionEnum.accountManager:
        return 'AccountManager';
      case UserSectionEnum.technical:
        return 'Technical';
      case UserSectionEnum.sales:
        return 'Sales';
      case UserSectionEnum.accounts:
        return 'Accounts';
    }
  }
}

enum UserSubSectionEnum {
  accountManager,
  technical,
  teleSales,
  sales,
  accounts;

  static UserSubSectionEnum fromServerString(String name) {
    switch (name) {
      case 'AccountManager':
        return UserSubSectionEnum.accountManager;
      case 'Technical':
        return UserSubSectionEnum.technical;
      case 'TeleSales':
        return UserSubSectionEnum.teleSales;
      case 'Accounts':
        return UserSubSectionEnum.accounts;
      case 'Sales':
        return UserSubSectionEnum.sales;
      default:
        throw ArgumentError('Invalid user sub-section: $name');
    }
  }

  String toServerString() {
    switch (this) {
      case UserSubSectionEnum.accountManager:
        return 'AccountManager';
      case UserSubSectionEnum.technical:
        return 'Technical';
      case UserSubSectionEnum.teleSales:
        return 'TeleSales';
      case UserSubSectionEnum.accounts:
        return 'Accounts';
      case UserSubSectionEnum.sales:
        return 'Sales';
    }
  }
}

enum UserRoleEnum {
  administrator,
  teamLeader,
  general,
  agent,
  head;

  static UserRoleEnum fromServerString(String name) {
    switch (name) {
      case 'Administrator':
        return UserRoleEnum.administrator;
      case 'TeamLeader':
        return UserRoleEnum.teamLeader;
      case 'General':
        return UserRoleEnum.general;
      case 'Agent':
        return UserRoleEnum.agent;
      case 'Head':
        return UserRoleEnum.head;
      default:
        throw ArgumentError('Invalid user role: $name');
    }
  }

  String toServerString() {
    switch (this) {
      case UserRoleEnum.administrator:
        return 'Administrator';
      case UserRoleEnum.teamLeader:
        return 'TeamLeader';
      case UserRoleEnum.general:
        return 'General';
      case UserRoleEnum.agent:
        return 'Agent';
      case UserRoleEnum.head:
        return 'Head';
    }
  }
}
