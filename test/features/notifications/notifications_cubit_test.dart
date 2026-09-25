import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vngrocery/core/network/api_client.dart';
import 'package:vngrocery/data/api/remote_data_source.dart';
import 'package:vngrocery/data/mock_data.dart';
import 'package:vngrocery/data/repositories.dart';
import 'package:vngrocery/features/notifications/controllers/notifications_cubit.dart';

Map<String, Object?> _message(String id, {bool read = false}) => {
  'notificationId': id,
  'kind': 'product.moderated',
  'title': 'Sản phẩm đã được duyệt',
  'body': 'published',
  'resourceType': 'product',
  'resourceId': 'product-1',
  'read': read,
  'createdAt': '2026-09-26T02:00:00Z',
};

http.Response _json(Object body, [int code = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  code,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

NotificationsCubit _cubit(MockClient client) => NotificationsCubit(
  repositories: AppRepositories.forTesting(
    MockDb.instance,
    RemoteDataSource(
      ApiClient(
        baseUrl: 'http://localhost:5050',
        tokenReader: () => 'token',
        client: client,
      ),
    ),
  ),
);

void main() {
  test('the unread count is the server total, not the page length', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/v1/me/notifications');
      return _json({
        'items': [_message('a'), _message('b')],
        // More than the page holds: the badge counts everything unread.
        'unread': 87,
      });
    });
    final cubit = _cubit(client);

    await cubit.load();

    expect(cubit.state.items, hasLength(2));
    expect(cubit.state.items.first.title, 'Sản phẩm đã được duyệt');
    expect(cubit.state.unread, 87);
    expect(cubit.state.failed, isFalse);
  });

  test('a load that fails says so instead of showing an empty inbox', () async {
    final cubit = _cubit(
      MockClient((_) async => _json({'error': 'nope'}, 500)),
    );

    await cubit.load();

    expect(cubit.state.failed, isTrue);
    expect(cubit.state.items, isEmpty);
  });

  test(
    'reading one message patches that row and takes the count from the server',
    () async {
      var loads = 0;
      final client = MockClient((request) async {
        if (request.method == 'GET') {
          loads++;
          return _json({
            'items': [_message('a'), _message('b')],
            'unread': 2,
          });
        }
        expect(request.url.path, '/v1/me/notifications/a/read');
        return _json({'marked': 1, 'unread': 1});
      });
      final cubit = _cubit(client);
      await cubit.load();

      await cubit.markRead(cubit.state.items.first);

      expect(cubit.state.items.first.read, isTrue);
      expect(cubit.state.items.last.read, isFalse);
      expect(cubit.state.unread, 1);
      // Patched in place rather than refetched: a reload would move the list
      // under the reader's thumb.
      expect(loads, 1);
    },
  );

  test('a message already read is not sent again', () async {
    var posts = 0;
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return _json({
          'items': [_message('a', read: true)],
          'unread': 0,
        });
      }
      posts++;
      return _json({'marked': 0, 'unread': 0});
    });
    final cubit = _cubit(client);
    await cubit.load();

    await cubit.markRead(cubit.state.items.first);

    expect(posts, 0);
  });

  test('a failed write leaves the row unread', () async {
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return _json({
          'items': [_message('a')],
          'unread': 1,
        });
      }
      return _json({'error': 'offline'}, 503);
    });
    final cubit = _cubit(client);
    await cubit.load();

    await cubit.markRead(cubit.state.items.first);

    // Greying out a row on a failed write would hide a message the reader has
    // not seen.
    expect(cubit.state.items.first.read, isFalse);
    expect(cubit.state.unread, 1);
  });

  test('marking everything read clears the rows and the count', () async {
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return _json({
          'items': [_message('a'), _message('b')],
          'unread': 2,
        });
      }
      expect(request.url.path, '/v1/me/notifications/read-all');
      return _json({'marked': 2, 'unread': 0});
    });
    final cubit = _cubit(client);
    await cubit.load();

    await cubit.markAllRead();

    expect(cubit.state.items.every((item) => item.read), isTrue);
    expect(cubit.state.unread, 0);
  });
}
