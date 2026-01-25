import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'DB_HOST', obfuscate: true)
  static final String dbHost = _Env.dbHost;
  @EnviedField(varName: 'DB_NAME', obfuscate: true)
  static final String dbName = _Env.dbName;
  @EnviedField(varName: 'DB_USER', obfuscate: true)
  static final String dbUser = _Env.dbUser;
  @EnviedField(varName: 'DB_PASSWORD', obfuscate: true)
  static final String dbPassword = _Env.dbPassword;
  @EnviedField(varName: 'DB_PORT', obfuscate: true)
  static final int dbPort = _Env.dbPort;

  @EnviedField(varName: 'SENTRY_DSN', obfuscate: true)
  static final String sentryDsn = _Env.sentryDsn;
  
  @EnviedField(varName: 'GOOGLE_AI_API_KEY', obfuscate: true)
  static final String googleAiApiKey = _Env.googleAiApiKey;
}
