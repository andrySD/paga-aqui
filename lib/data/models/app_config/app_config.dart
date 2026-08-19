class AppConfig {
  const AppConfig({required this.maintenanceMode});

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(maintenanceMode: json['maintenance_mode'] == true);
  }

  final bool maintenanceMode;
}
