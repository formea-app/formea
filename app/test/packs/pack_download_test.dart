import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:board_app/packs/pack_download.dart';
import 'package:board_app/packs/pack_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/fakes.dart';
import '../support/test_zip.dart';
import 'pack_store_test.dart' show awsZip, strangerZip;

final class RecordingClient {
  RecordingClient(this.respond);

  final FutureOr<http.StreamedResponse> Function(http.BaseRequest request)
  respond;

  final List<http.BaseRequest> requests = [];

  http.Client call() => MockClient.streaming((request, _) async {
    requests.add(request);
    return respond(request);
  });
}

http.StreamedResponse zipAnswer(Uint8List bytes, {int chunks = 4}) {
  final size = (bytes.length / chunks).ceil();
  return http.StreamedResponse(
    Stream.fromIterable([
      for (var i = 0; i < bytes.length; i += size)
        bytes.sublist(i, i + size > bytes.length ? bytes.length : i + size),
    ]),
    200,
    contentLength: bytes.length,
  );
}

final Uri _a = Uri.parse('https://owner.example/a.zip');
final Uri _b = Uri.parse('https://owner.example/files/b.zip');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('downloadPackZips', () {
    test(
      'fetches every zip in order, reporting progress up to the end',
      () async {
        final client = RecordingClient(
          (r) => zipAnswer(r.url == _a ? awsZip : strangerZip),
        );
        final seen = <PackDownloadProgress>[];
        final got = await downloadPackZips(client(), [
          _a,
          _b,
        ], onProgress: seen.add);
        expect(got, isA<PackDownloaded>());
        final zips = (got as PackDownloaded).zips;
        expect([for (final z in zips) z.name], ['a.zip', 'b.zip']);
        expect(zips.first.bytes, awsZip);
        expect(zips.last.bytes, strangerZip);
        expect([for (final r in client.requests) r.url], [_a, _b]);
        for (final r in client.requests) {
          expect(r.method, 'GET');
          expect(
            r.headers.keys.map((k) => k.toLowerCase()),
            isNot(contains('cookie')),
          );
          expect(
            r.headers.keys.map((k) => k.toLowerCase()),
            isNot(contains('authorization')),
          );
        }
        final fractions = [for (final p in seen) ?p.fraction];
        expect(fractions, isNotEmpty);
        for (var i = 1; i < fractions.length; i++) {
          expect(fractions[i], greaterThanOrEqualTo(fractions[i - 1]));
        }
        expect(fractions.last, 1);
        expect(seen.map((p) => p.files).toSet(), {2});
      },
    );

    test('a page instead of a zip is refused at its first bytes', () async {
      final html = Uint8List.fromList(
        utf8.encode('<!doctype html><title>Moved</title>' * 50),
      );
      var chunks = 0;
      final client = RecordingClient(
        (_) => http.StreamedResponse(
          Stream.fromIterable([for (var i = 0; i < 10; i++) html]).map((c) {
            chunks++;
            return c;
          }),
          200,
        ),
      );
      final got = await downloadPackZips(client(), [_a]);
      expect(got, isA<PackDownloadFailed>());
      expect(
        (got as PackDownloadFailed).problem,
        PackDownloadProblem.unexpected,
      );
      expect(got.url, _a);
      expect(chunks, lessThan(10), reason: 'stops reading at once');
    });

    test('an error status, a dropped connection and a cut-off zip are '
        'network failures', () async {
      for (final respond
          in <FutureOr<http.StreamedResponse> Function(http.BaseRequest)>[
            (_) => http.StreamedResponse(const Stream.empty(), 404),
            (_) => throw http.ClientException('no route to host'),
            (_) => http.StreamedResponse(
              Stream.value(awsZip.sublist(0, 20)),
              200,
              contentLength: awsZip.length,
            ),
            (_) => http.StreamedResponse(() async* {
              yield awsZip.sublist(0, 20);
              throw http.ClientException('reset');
            }(), 200),
          ]) {
        final got = await downloadPackZips(RecordingClient(respond)(), [_a]);
        expect(got, isA<PackDownloadFailed>());
        expect(
          (got as PackDownloadFailed).problem,
          PackDownloadProblem.network,
        );
      }
    });

    test(
      'more than the cap, or over its announced length, is refused',
      () async {
        final announcedTooBig = await downloadPackZips(
          RecordingClient(
            (_) => http.StreamedResponse(
              Stream.value(awsZip),
              200,
              contentLength: 1 << 40,
            ),
          )(),
          [_a],
        );
        expect(
          (announcedTooBig as PackDownloadFailed).problem,
          PackDownloadProblem.unexpected,
        );
        final grows = await downloadPackZips(
          RecordingClient((_) => zipAnswer(awsZip))(),
          [_a],
          maxBytes: awsZip.length - 1,
        );
        expect(
          (grows as PackDownloadFailed).problem,
          PackDownloadProblem.unexpected,
        );
      },
    );

    test('plain http is never fetched', () async {
      final client = RecordingClient((_) => zipAnswer(awsZip));
      final got = await downloadPackZips(client(), [
        Uri.parse('http://owner.example/a.zip'),
      ]);
      expect(
        (got as PackDownloadFailed).problem,
        PackDownloadProblem.unexpected,
      );
      expect(client.requests, isEmpty);
    });

    test(
      'Cancel stops a transfer that is waiting for its next bytes',
      () async {
        final body = StreamController<List<int>>();
        final cancel = PackDownloadCancel();
        final client = RecordingClient(
          (_) => http.StreamedResponse(
            body.stream,
            200,
            contentLength: awsZip.length,
          ),
        );
        final pending = downloadPackZips(
          client(),
          [_a, _b],
          cancel: cancel,
          onProgress: (p) {
            if (p.received > 0) cancel.cancel();
          },
        );
        body.add(awsZip.sublist(0, 16));
        expect(await pending, isA<PackDownloadCancelled>());
        expect(
          client.requests,
          hasLength(1),
          reason: 'the second zip is not asked for',
        );
        await body.close();
      },
    );
  });

  group('PackStore.download', () {
    test('fetches the recipe addresses and builds the library', () async {
      final client = RecordingClient((_) => zipAnswer(awsZip));
      final services = await memoryServices(packDownloads: client.call);
      final packs = services.packs;
      final recipe = (await packs.recipe('aws'))!.recipe;
      var building = 0;
      final outcome = await packs.download('aws', onBuilding: () => building++);
      expect(outcome.ok, isTrue, reason: '${outcome.problem}');
      expect(outcome.icons, 2);
      expect(building, 1);
      expect(packs.isImported('aws'), isTrue);
      expect([
        for (final r in client.requests) r.url.toString(),
      ], recipe.directDownloads);
    });

    test('Google Cloud asks for its three zips; other contents are not '
        'the download', () async {
      final notIcons = testZip({'Read Me.txt': 'release notes'});
      final client = RecordingClient((_) => zipAnswer(notIcons));
      final services = await memoryServices(packDownloads: client.call);
      final outcome = await services.packs.download('gcp');
      expect(outcome.problem, PackImportProblem.unexpectedDownload);
      expect(client.requests, hasLength(3));
      expect(services.packs.isImported('gcp'), isFalse);
    });

    test('services in memory never reach the network', () async {
      final services = await memoryServices();
      final outcome = await services.packs.download('aws');
      expect(outcome.problem, PackImportProblem.downloadFailed);
    });

    test('a pack whose recipe lists no download is not fetched', () async {
      final client = RecordingClient((_) => zipAnswer(awsZip));
      final services = await memoryServices(packDownloads: client.call);
      final outcome = await services.packs.download('k8s');
      expect(outcome.problem, PackImportProblem.failed);
      expect(client.requests, isEmpty);
    });

    test('a cancelled download changes nothing', () async {
      final body = StreamController<List<int>>();
      final client = RecordingClient(
        (_) => http.StreamedResponse(body.stream, 200),
      );
      final services = await memoryServices(packDownloads: client.call);
      final cancel = PackDownloadCancel();
      final pending = services.packs.download(
        'aws',
        cancel: cancel,
        onProgress: (p) {
          if (p.received > 0) cancel.cancel();
        },
      );
      await Future<void>.delayed(Duration.zero);
      body.add(awsZip.sublist(0, 16));
      final outcome = await pending;
      expect(outcome.problem, PackImportProblem.cancelled);
      expect(services.packs.isImported('aws'), isFalse);
      await body.close();
    });
  });
}
