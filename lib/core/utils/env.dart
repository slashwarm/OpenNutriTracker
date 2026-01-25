import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'SENTRY_DSN', obfuscate: true)
  static final String sentryDsn = _Env.sentryDsn;
  
  @EnviedField(varName: 'GOOGLE_AI_API_KEY', obfuscate: true)
  static final String googleAiApiKey = _Env.googleAiApiKey;

  @EnviedField(varName: 'FDC_API_KEY', obfuscate: true)
  static final String fdcApiKey = _Env.fdcApiKey;
}
