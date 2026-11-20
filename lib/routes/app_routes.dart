abstract final class AppRoutes {
  static const splash = '/splash',
      pin = '/pin',
      home = '/home',
      properties = '/properties',
      tenants = '/tenants',
      contracts = '/contracts',
      payments = '/payments',
      settings = '/settings',
      about = '/about/:section';
  static const tabs = [home, properties, tenants, contracts, payments];
}
