import 'package:handrills/services/config_service.dart';

/// Answers at once with [config], without calling the API: the fake clock
/// of `testWidgets` never finishes a real request.
class FixedConfigService extends ConfigService {
  FixedConfigService([this.config = const Config(enableAuth: false)]);

  final Config config;

  @override
  Future<Config> getConfig() async => config;
}
