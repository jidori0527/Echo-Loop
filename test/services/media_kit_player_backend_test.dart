import 'dart:async';

import 'package:echo_loop/services/media_kit_player_backend.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

void main() {
  /// 构建视频视图并在指定系统文字缩放的 context 中取出 [Video]。
  ///
  /// 视频需要原生纹理，测试环境不挂载 Video 本身，只执行外层 Builder 拿到配置。
  Future<Video> buildVideoWidget(
    WidgetTester tester, {
    TextScaler textScaler = TextScaler.noScaling,
  }) async {
    final backend = MediaKitPlayerBackend(
      player: Player(platformPlayer: _TestPlatformPlayer()),
    );
    final view = backend.buildVideoView(viewportSize: const Size(390, 844));

    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: textScaler),
          child: Builder(
            builder: (buildContext) {
              context = buildContext;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    final frameGate =
        (view as Builder).builder(context) as ValueListenableBuilder<bool>;
    return frameGate.child! as Video;
  }

  testWidgets('视频随心听进入后台时不自动暂停播放器', (tester) async {
    final video = await buildVideoWidget(tester);

    expect(video.pauseUponEnteringBackgroundMode, isFalse);
  });

  testWidgets('视频字幕跟随系统文字缩放', (tester) async {
    final video = await buildVideoWidget(
      tester,
      textScaler: const TextScaler.linear(1.5),
    );

    expect(video.subtitleViewConfiguration.textScaler?.scale(10), 15);
  });
  group('多音轨选轨（与 FFmpeg preferredAudioMapForPath 同规则）', () {
    test('多音轨优先德语轨', () {
      final tracks = [
        const AudioTrack('1', 'English', 'eng'),
        const AudioTrack('2', 'Deutsch', 'deu'),
      ];
      expect(pickPreferredAudioTrack(tracks)?.id, '2');
    });

    test('没有德语轨时取第一条', () {
      final tracks = [
        const AudioTrack('1', 'English', 'eng'),
        const AudioTrack('2', 'Français', 'fra'),
      ];
      expect(pickPreferredAudioTrack(tracks)?.id, '1');
    });

    test('单音轨或空列表返回 null，保持自动选择', () {
      expect(
        pickPreferredAudioTrack([const AudioTrack('1', 'Deutsch', 'deu')]),
        isNull,
      );
      expect(pickPreferredAudioTrack(const []), isNull);
    });
  });
}

class _TestPlatformPlayer extends PlatformPlayer {
  _TestPlatformPlayer() : super(configuration: const PlayerConfiguration());

  /// 原生句柄永不就绪：VideoController 会挂起而不是报错，测试只关心配置。
  @override
  Future<int> get handle => Completer<int>().future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
