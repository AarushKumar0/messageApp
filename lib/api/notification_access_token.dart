import 'dart:developer';
import 'package:googleapis_auth/auth_io.dart';

class NotificationAccessToken {
  static String? _token;

  static Future<String?> get getToken async => _token ?? await _getAccessToken();

  static Future<String?> _getAccessToken() async {
    try {
      const fMessagingScope = 'https://www.googleapis.com/auth/firebase.messaging';

      final client = await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson({
  "type": "service_account",
  "project_id": "messages-bf823",
  "private_key_id": "7ac5f144a67e3038765fbc3be04abf2af6944d41",
  "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQDUF+masUCTCfla\n0bs8Zekfld1heXxm2c3PA7Ksq5rkWXx6nIMyLmkn5ODQUWwwYN3DwzNRh0gDSFd7\nrRI1HyzCXcnBXkZoeH5r9n8fYvNbKeySiEPxS+sSj5VK4cMDOC+nCyVvBYmim1Bn\nirwLGK+Dg6xCycDAYuBa5vgyXxp4QzTCzGFUe/I3srHjLsGbw8uOt7APfkwibVfM\ncRJ8HLEZFX+LhRePt4Vd8ZqA8E2XfKUk+ucGwp2QHx+qmfyjAzq6zMH7lR58EqHm\neaLKCwPPr4Rbt2tItWnE8eBdWeBrg21Cx/ME0gd0vAKyqSAqLpAU7KqkuwmQx+vP\nLOBTmdfzAgMBAAECggEAAmqfu0CTKBNThEp8DYtqgg64Xho+8oI/YY3wIbgc0WA7\nPL+YXeCAfmqRrMRYuesvBUJHZrTmlNiX3C1gvG4CZqTtHdpmOl3kSg4EOcY48cxC\n/HjRliftLqHbK7MlAF4W0OdQ6F7R4bvor4O5pVvrizfBvssP4Q4SjCAyKlf1QPLo\nJRQTMC8OevKay9jttXi3uo8QAVnLQZ4K0NVyIYOki/N3+33bv3ELfBs1gffHeMXt\nPR1a470I0v9lLsd6MKXDGNTMlpDM+Ga+KZ0gQvyQJLhvKfEa9jWJy7IMqVJF01cE\nrqKBey16tmnZgU6XB4RK+ZuSVVeGuHr3c0prNTsxYQKBgQD/v10+vRM6UBd9lLp5\nvb0LmSYXO4dMAFt9KVD8Ia77uFmhGEqr6MtZRQY7tR3iWKTxMNHjc47z6pKclaVT\nkHvZnNtQfZiNEksAGDvaENRdgZKcQgo1cxvTxZ17koyARRF86L5ZZ/wnZhdrgokb\nHT5nmEfdqNMMItq/Nct7XQonEwKBgQDUTYP1AfLuJA3wPAj8efEVBr+EDBabrTIJ\nGbo9uaUOfA2XSi0SCH9ytImWRqHkqYBO+P8VO82cigMSz1aWLFx5fswZ6Hojf1cO\nH86tbdBnZjjsFeGyugkTkZrUBSRoM96T8AjxdFM4t/OBo1sc+oUXacV+Zmgfb+KR\n46aLyjtHoQKBgExgZgR6iud7S8ihRh9dXru7/PgrOvijkq8KS7lAhfV+1KWbj5FP\ncIs0Zewm5snWF0xAfC4lMKf/gdFpj3opSBNxGL4tBAX9VJCurBEvvXw/Wf14a3wS\n6FiSR7nDxln4RoS7LT2eJFvPzWa6ESAb16sweyXjaUPSlOlNs3sgCgwpAoGBAJeR\n4+TXCF42hXD/G5dNY+4UDEU08Csiwrc2k/2ffZTSwk1B2t2mDX+SHyyXrtt2nDFF\nma/KK2hYLAuQ1YuPjlH7UbIphJG1RyzBTqgI36ICnB8JHEKiiPpcmMJIDY8LgRvz\nYh8oYoX65rGmM9WDkeN+U06DxFC1a3empO/maN4hAoGBAOj56RA7pNxIvWACEcvY\n+XxSAG3gGVEV4eo7uaw5OemHsuffYPKOR50Y34e/idAyssfisPacX83Wait4JI4E\nvdrJnnEX+58G9/RK4KWjeQeuImTCNFlWEsTFMJTRt9IHl4j4odojMG1UzBSMALNM\njHeFgl5+nhdIW3+a438vxfG9\n-----END PRIVATE KEY-----\n",
  "client_email": "firebase-adminsdk-fbsvc@messages-bf823.iam.gserviceaccount.com",
  "client_id": "110207744365569570985",
  "auth_uri": "https://accounts.google.com/o/oauth2/auth",
  "token_uri": "https://oauth2.googleapis.com/token",
  "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
  "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40messages-bf823.iam.gserviceaccount.com",
  "universe_domain": "googleapis.com"
}
),
        [fMessagingScope],
      );

      _token = client.credentials.accessToken.data;
      return _token;
    } catch (e) {
      log('$e');
      return null;
    }
  }
}
