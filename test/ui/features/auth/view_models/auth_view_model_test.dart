import 'dart:convert';

import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'AuthViewModel validates anix://oauth/callback and clears lock on failure',
    () async {
      final repo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: repo,
        enableDeepLinks: false,
      );
      await authVm.initialize();

      final badPathUri = Uri.parse('anix://other/path#access_token=abc');
      expect(await authVm.handleOAuthRedirectUri(badPathUri), isFalse);

      final uri = Uri.parse(
        'anix://oauth/callback#access_token=secret_tok_999&token_type=Bearer&expires_in=31536000',
      );
      final ok = await authVm.handleOAuthRedirectUri(uri);

      expect(ok, isTrue);
      expect(repo.lastSignedToken, 'secret_tok_999');
      expect(authVm.session.isAuthenticated, isTrue);
      expect(authVm.session.username, 'TestUser');
    },
  );

  test(
    'AuthViewModel handles malformed OAuth fragment, resets token lock on guest, and clears error on signOut',
    () async {
      final graphql = AniListGraphqlService(
        client: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'data': {
                'Viewer': {'id': 7, 'name': 'Neko'},
              },
            }),
            200,
          );
        }),
      );
      final storage = AuthStorageService(
        secureStorage: const ThrowingSecureStorage(),
      );
      final repo = CountingAuthRepository(
        graphqlService: graphql,
        storageService: storage,
      );
      final vm = AuthViewModel(authRepository: repo, enableDeepLinks: false);
      await vm.initialize();

      // Malformed UTF-8 percent encoding should not throw out of handleOAuthRedirectUri.
      final badOk = await vm.handleOAuthRedirectUri(
        Uri.parse('anix://oauth/callback#access_token=%C3%28'),
      );
      expect(badOk, isFalse);
      expect(vm.error, isNotNull);

      await vm.signOut();
      expect(vm.error, isNull);

      // Same token should be accepted again after enterAsGuest.
      final firstOk = await vm.handleOAuthRedirectUri(
        Uri.parse('anix://oauth/callback#access_token=same_tok'),
      );
      expect(firstOk, isTrue);

      await vm.enterAsGuest();
      final secondOk = await vm.handleOAuthRedirectUri(
        Uri.parse('anix://oauth/callback#access_token=same_tok'),
      );
      expect(secondOk, isTrue);
      expect(repo.signInCalls, 2);

      vm.dispose();
      graphql.close();
    },
  );
}
