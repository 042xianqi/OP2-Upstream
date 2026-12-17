// ignore_for_file: file_names

import 'package:flutter/material.dart';

/// One shipped KAIYANG build: what this fork changed and what came upstream.
typedef KaiyangChangelogEntry = ({
  String version,
  String date,
  List<String> fork,
  List<String> upstream,
});

/// Version history owned by this fork. Every entry folds open into two buckets:
/// what this fork changed, and what was inherited from the official project.
/// Newest first; never mirrors upstream release notes.
const List<
    ({String version, String date, List<String> fork, List<String> upstream})>
    kaiyangChangelogEntries = <
        ({String version, String date, List<String> fork, List<String> upstream})>[
  (
    version: '2.0.0-yang0.2.75',
    date: '2026-12-17',
    fork: <String>[
      '关闭 Impeller 局部重绘（EnablePartialRepaint=false），修复文字变成噪点块、整屏白化与撕裂',
      '同步官方 4b359faa4e（+10），含新的备份/恢复流程（choice .sqlite 文件）',
      '版本号 yang0.2.75+87 / preview.74',
    ],
    upstream: <String>[
      'fix(backup): restore selected SQLite files and refresh open chats on iOS',
      'fix(chat): isolate cross-model reasoning and explain compaction and context limit failures',
      'feat(relay): release 0.3.0 with reverse ICE negotiation and path statistics',
      'perf(chat): bound live activity rows and compact Markdown replay',
      'fix(settings): wrap model badges and provider balance on narrow layouts',
      'feat(plugins): deploy one ToolPkg to Android Debug and verify the active archive',
      'feat(ui): stream model actions and live voice corrections through the automation plugin',
    ],
  ),
  (
    version: '2.0.0-yang0.2.74',
    date: '2026-12-17',
    fork: <String>[
      '同步官方 efbd23f63079（+17），引擎升级 operit.19',
      '版本号 yang0.2.74+86 / preview.73',
    ],
    upstream: <String>[
      'feat(relay): ship 0.2.0 with group, peer and traffic dashboards',
      'feat: persist chat environment transitions and improve package errors',
      'Use operit.19 native OHOS WebView composition and synchronized engines',
      'fix(android): release stale UI endpoints and submit radius transactions safely',
      'perf(chat): anchor long live thinking and tool groups at the latest activity',
      'feat: improve marketplace search and API filters, expand image workbench',
      'fix(markdown): isolate table scrollbars from viewport padding',
      'fix(android): keep UI automation running with the screen off',
      'fix(ui): stop table scrollbar inheriting bottom safe-area padding (#710)',
    ],
  ),
  (
    version: '2.0.0-yang0.2.73',
    date: '2026-12-16',
    fork: <String>[
      '修复设置页被不可关闭的备份目录弹窗遮挡（“稍后设置”现在跨重启生效）',
      '备份目录提示遮罩改为可点击关闭，不再堵住整个界面',
      '版本号 yang0.2.73+85 / preview.72',
    ],
    upstream: <String>[
      '无新的官方同步，仅修复备份目录提示遮挡',
    ],
  ),
  (
    version: '2.0.0-yang0.2.72',
    date: '2026-12-16',
    fork: <String>[
      '同步官方 d0ddc24109（+63），引擎升级 operit.18',
      '版本号 yang0.2.72+84 / preview.71',
    ],
    upstream: <String>[
      'feat(remote): add pinned viewport and direct touch control',
      'feat(core): billing rates / key pool overrides / relay quota probing',
      'fix(space): preserve local snapshot identity and add node recovery actions',
      'fix(mcp): persist oversized tool results for paged reads',
      'fix(sync): allow Core handoff while file downloads are pending',
      'chore(release): adopt Flutter operit.18 for Android rendering SDK',
    ],
  ),
  (
    version: '2.0.0-yang0.2.71',
    date: '2026-12-15',
    fork: <String>[
      '恢复 KAIYANG 品牌牌（关于页，静态渐变边框）',
      '恢复设置→运行时的工作区文件同步开关（默认关闭）',
      '版本号 yang0.2.71+83 / preview.70',
    ],
    upstream: <String>[
      '无新的官方同步，仅恢复掉落的 forks 定制',
    ],
  ),
  (
    version: '2.0.0-yang0.2.70',
    date: '2026-12-13',
    fork: <String>[
      '同步官方 +70 (46f252e3)，引擎保持 operit.17',
      '适配官方 About 页重构（SatinSectionCard）',
      '版本号 yang0.2.70+82 / preview.69',
    ],
    upstream: <String>[
      'feat(release): automate HarmonyOS uploads through Connect API',
    ],
  ),
  (
    version: '2.0.0-yang0.2.66',
    date: '2026-12-10',
    fork: <String>[
      '同步官方 +66 (fafd132f)，引擎保持 operit.16',
      '修正 runtime 构建：verify_alpine_node24.py 跟随官方迁移到 tools/runtime/node24/',
      '版本号 yang0.2.66+80 / preview.67',
    ],
    upstream: <String>[
      'fix(workspace): streamline session navigation and bundle HarmonyOS fonts',
    ],
  ),
  (
    version: '2.0.0-yang0.2.65',
    date: '2026-12-09',
    fork: <String>[
      '同步官方 +65 (8ca90494)：引擎升级至 operit.16，官方 tools/ 目录大规模重构',
      '跟随迁移：starter.cpp 改名到 tools/apps/builtin/android-shizuku/，包名前缀匹配已适配',
      '版本号 yang0.2.65+79 / preview.66',
    ],
    upstream: <String>[
      'Declare HarmonyOS tablet, 2-in-1 and wearable support',
    ],
  ),
  (
    version: '2.0.0-yang0.1.9',
    date: '2026-12-03',
    fork: <String>[
      '\u4fee\u590d\u7fa4\u7ec4\u89d2\u8272\u5361\u201c\u597d\u597d\u5c31\u5207\u6362\u5230\u6a21\u578b\u201d\uff1a\u63d2\u4ef6\u914d\u7f6e\u89e3\u6790\u5931\u8d25\u4e0d\u518d\u6c38\u4e45\u6458\u6389\u63d2\u4ef6\uff0c\u4e0b\u6b21\u8f6e\u4ecd\u4f1a\u91cd\u8bd5',
      '\u591a\u63d2\u4ef6\u540c\u65f6\u6ce8\u518c\u914d\u7f6e\u89e3\u6790\u65f6\u6539\u4e3a\u786e\u5b9a\u6027\u9009\u62e9\u5e76\u8bb0\u5f55\u544a\u8b66\uff0c\u4e0d\u518d\u6574\u4e2a\u8fdb\u7a0b\u9000\u56de\u6a21\u578b',
      '\u63d2\u4ef6\u914d\u7f6e\u89e3\u6790\u8d85\u65f6 10 \u79d2\u6539\u4e3a 30 \u79d2\uff0c\u8d1f\u8f7d\u9ad8\u65f6\u4e0d\u518d\u8bef\u5224',
      '\u4fee\u590d\u5386\u53f2\u6d88\u606f\u8eab\u4efd\u9519\u4f4d\uff1a\u7eaf\u6a21\u578b\u8f6e\u6b21\u4e0d\u518d\u628a\u6a21\u578b\u540d\u5199\u8fdb\u89d2\u8272\u540d\uff0c\u8bfb\u53d6\u4fa7\u4e0d\u518d\u56e0\u8eab\u4efd\u5b57\u6bb5\u7f3a\u5931\u800c\u629b\u5f02\u5e38',
      '\u89d2\u8272\u5361\u4f1a\u8bdd\u7ed1\u5b9a\u88ab\u5220\u540e\u4e0d\u518d\u9759\u9ed8\u9000\u56de\u6a21\u578b\uff0c\u6539\u4e3a\u660e\u786e\u62a5\u9519',
      '\u7fa4\u7ec4\u8f6e\u6b21\u4e0a\u9650\u4ece 5 \u8f6e\u63d0\u5230\u9ed8\u8ba4 8 \u8f6e\u3001\u6700\u9ad8 20 \u8f6e\uff0c\u53ef\u914d\u7f6e',
      '\u65b0\u589e\u5185\u7f6e\u63d2\u4ef6\u300c\u7fa4\u7ec4\u56e2\u961f\u300d\uff1a\u5d4c\u5957\u5b50\u7fa4\u7ec4\uff0c\u5927\u7fa4\u7ba1\u5c0f\u7fa4\uff0c\u5e26\u5faa\u73af\u68c0\u6d4b\u4e0e\u6df1\u5ea6\u4e0a\u9650',
    ],
    upstream: const <String>[],
  ),
  (
    version: '2.0.0-yang0.1.8',
    date: '2026-12-03',
    fork: <String>[
      '\u64a4\u9500\u81ea\u5df1\u7684 Snapshot \u4f20\u8f93\u8865\u4e01\uff1a\u5b98\u65b9\u5df2\u81ea\u884c\u4fee\u590d encode() \u8fd4\u56de Result \u5e76\u8865\u9f50\u5206\u652f',
      '\u5408\u5e76\u51b2\u7a81\u53d6\u5b98\u65b9\u5b9e\u73b0\uff0cresultContent \u6b8b\u7559\u5f15\u7528\u4e00\u5e76\u6e05\u6389',
    ],
    upstream: <String>[
      '\u540c\u6b65\u5b98\u65b9 main \u81f3 de0f11963\uff0c\u5171 20 \u4e2a\u63d0\u4ea4\u3001300 \u4e2a\u6587\u4ef6',
      '\u8bbe\u5907\u540c\u6b65\u5c55\u793a\u5230\u62d3\u6251\u8def\u5f84\u3001\u8fdc\u7a0b\u624b\u52bf\u4e0e\u7f16\u8f91\u952e',
      'provider \u6a21\u578b\u6dfb\u52a0\u4e0e\u540c\u6b65\u6d41\u7a0b\u7cbe\u7b80\uff1bDeepSeek \u672a\u6807\u6ce8\u7c7b\u578b\u5de5\u5177\u53c2\u6570\u89e3\u6790',
      '\u6587\u4ef6\u7f16\u8f91\u5de5\u5177\u5728\u6587\u4ef6\u7cfb\u7edf\u5185\u5339\u914d\u5e94\u7528\uff0c\u5171\u4eab\u5feb\u7167\u7f16\u7801\u8865\u9f50',
      'Android 16 KB \u539f\u751f\u5e93\u5bf9\u9f50\u6821\u9a8c\uff1bpnpm \u9501\u5b9a 12.23.0 \u5e76\u8d70 corepack',
      '\u63d2\u4ef6\u6784\u5efa\u5de5\u5177\u94fe\u4fee\u590d\u4e0e\u6269\u5c55\u8be6\u60c5\u5c55\u793a\u5b8c\u5584',
    ],
  ),
  (
    version: '2.0.0-yang0.1.7',
    date: '2026-12-02',
    fork: <String>[
      '\u66f4\u65b0\u65e5\u5fd7\u4ece\u5173\u4e8e\u9875\u62bd\u79bb\u4e3a\u72ec\u7acb\u9875\u9762\uff1a\u5173\u4e8e\u9875\u53ea\u7559\u4e00\u884c\u300c\u66f4\u65b0\u65e5\u5fd7\u300d\u5165\u53e3\uff0c\u4e0d\u518d\u5360\u7528\u9875\u9762\u4f4d\u7f6e',
      '\u72ec\u7acb\u9875\u5e26 AppBar\u3001\u72ec\u7acb\u6eda\u52a8\u4e0e\u56de\u9000\uff0c\u7248\u672c\u6761\u76ee\u4ecd\u6309\u300c\u672c fork \u6539\u52a8 / \u5b98\u65b9\u4e0a\u6e38\u300d\u4e24\u7ec4\u6298\u53e0',
    ],
    upstream: const <String>[],
  ),
  (
    version: '2.0.0-yang0.1.6',
    date: '2026-12-02',
    fork: <String>[
      '\u66f4\u65b0\u65e5\u5fd7\u6539\u4e3a\u53ef\u6298\u53e0\u4e8c\u7ea7\u83dc\u5355\uff1a\u6bcf\u6761\u7248\u672c\u9ed8\u8ba4\u6536\u8d77\uff0c\u70b9\u5f00\u5206\u300c\u672c fork \u6539\u52a8\u300d\u4e0e\u300c\u5b98\u65b9\u4e0a\u6e38\u300d\u4e24\u7ec4',
      '\u6298\u53e0\u6807\u9898\u663e\u793a\u4e24\u7ec4\u6761\u76ee\u6570\u91cf\uff0c\u4e00\u773c\u770b\u51fa\u8fd9\u4e00\u7248\u662f\u81ea\u7814\u4e3a\u4e3b\u8fd8\u662f\u8ddf\u968f\u5b98\u65b9',
    ],
    upstream: const <String>[],
  ),
  (
    version: '2.0.0-yang0.1.5',
    date: '2026-12-02',
    fork: <String>[
      '\u64a4\u9500\u63d2\u4ef6\u94a9\u5b50\u8d85\u65f6\u6539\u52a8\uff0c\u6062\u590d\u5b98\u65b9\u9ed8\u8ba4\u503c\uff0810 \u79d2\u8d85\u65f6\u3001\u4e0a\u9650 60 \u79d2\uff09',
    ],
    upstream: <String>[
      '\u540c\u6b65\u5b98\u65b9 main \u81f3 89a45981f\uff0c\u5171\u5e76\u5165 132 \u4e2a\u63d0\u4ea4\uff08\u4e3b\u4f53\u4e3a\u591a\u8eab\u4efd\u7f51\u5173\u91cd\u6784\uff09',
    ],
  ),
  (
    version: '2.0.0-yang0.1.4',
    date: '2026-12-02',
    fork: <String>[
      '\u4fee\u590d\u6a21\u578b\u4e0b\u8f7d\u88ab CDN \u62d2\u7edd\uff1a\u8bf7\u6c42\u7edf\u4e00\u643a\u5e26 User-Agent\uff0cmodelscope \u4e0d\u518d\u8fd4\u56de 403',
      '\u4e0b\u8f7d\u65ad\u70b9\u7eed\u4f20\uff1a\u670d\u52a1\u5668\u5ffd\u7565 Range \u8fd4\u56de\u6574\u6587\u4ef6\u65f6\u81ea\u52a8\u4ece\u5934\u91cd\u4e0b\uff0c\u4e0d\u518d\u76f4\u63a5\u62a5\u9519',
      '\u6e05\u7406\u8bef\u63d0\u4ea4\u7684 UI \u6d4b\u8bd5\u4ea7\u7269\u76ee\u5f55\uff0c\u4ed3\u5e93\u4e0d\u518d\u8ddf\u8e2a\u8fd0\u884c\u8f93\u51fa',
    ],
    upstream: const <String>[],
  ),
  (
    version: '2.0.0-yang0.1.3',
    date: '2026-12-02',
    fork: <String>[
      '\u79fb\u9664 TTS \u5f00\u7bb1\u8bed\u97f3\u5361\u7247\u4e0e\u4e00\u952e\u5b89\u88c5\u5165\u53e3\uff0c\u6062\u590d\u5b98\u65b9\u8bed\u97f3\u8bbe\u7f6e\u754c\u9762',
      '\u5df2\u914d\u7f6e\u7684 TTS \u4f9b\u5e94\u5546\u4e0e\u5f53\u524d\u9009\u4e2d\u9879\u5b8c\u6574\u4fdd\u7559',
    ],
    upstream: const <String>[],
  ),
  (
    version: '2.0.0-yang0.1.2',
    date: '2026-12-02',
    fork: <String>[
      '\u4fee\u590d summarizeMemory \u4e0e\u6d88\u606f hook \u53c2\u6570\uff0c\u5bf9\u9f50\u5b98\u65b9 per-runtime API',
      '\u4e0a\u4e0b\u6587\u538b\u7f29\u4e0e token \u7528\u91cf\u900f\u4f20\u6309\u5b98\u65b9\u5b9e\u73b0\u91cd\u5efa',
    ],
    upstream: const <String>[],
  ),
  (
    version: '2.0.0-yang0.1.1',
    date: '2026-12-02',
    fork: <String>[
      '\u4fdd\u7559 app.operit* \u5305\u540d\u6821\u9a8c\u4e0e operitApplicationId \u53c2\u6570\u5316',
      '\u7ec8\u7aef rootfs \u53ef\u5728\u914d\u7f6e\u91cc\u6307\u5b9a\u7edd\u5bf9\u8def\u5f84\uff0c\u4e0d\u518d\u88ab\u91cd\u89e3\u538b\u6e05\u6389',
    ],
    upstream: <String>[
      '\u5408\u5e76\u5b98\u65b9\u4e3b\u7ebf 6cb3333e5\uff1aPR605 \u591a\u8eab\u4efd\u9694\u79bb\u7531\u5b98\u65b9\u6b63\u5f0f\u5408\u5165',
      '\u65b0\u589e Root \u7ec8\u7aef\u5b58\u50a8\u52a9\u624b\u3001\u8bbe\u5907\u7a7a\u95f4\u56fe\u4e0e\u81ea\u52a8\u8fde\u63a5\u62d3\u6251',
    ],
  ),
  (
    version: '2.0.0-yang0.1.0',
    date: '2026-12-02',
    fork: <String>[
      '\u4fdd\u7559 app.operit* \u5305\u540d\u6821\u9a8c\u4e0e operitApplicationId \u53c2\u6570\u5316',
    ],
    upstream: <String>[
      '\u5f15\u5165 PR605\uff1a\u8fd0\u884c\u65f6\u72b6\u6001\u6309\u5b9e\u4f8b\u9694\u79bb\uff0c\u4fee\u590d\u8eab\u4efd\u4e32\u6570\u636e\u4e0e\u63d2\u4ef6 hook \u4e92\u76d6',
      '\u5b58\u50a8\u69fd\u4f4d\u6539\u4e3a first-writer-wins\uff0c\u591a\u8eab\u4efd\u4e0d\u518d\u843d\u9519\u5e93',
      '\u8f7d\u8377\u56fe\u6539\u4e3a\u6309\u8eab\u4efd\u5206\u914d\uff0c\u5207\u6362\u8eab\u4efd\u540e\u6570\u636e\u843d\u5230\u72ec\u7acb\u5b58\u50a8',
    ],
  ),
  (
    version: '2.0.0-yang0.0.6',
    date: '2026-12-01',
    fork: <String>[
      '\u4fdd\u7559 app.operit* \u5305\u540d\u524d\u7f00\u6821\u9a8c\uff0cShizuku \u5728 app.operit.yang \u4e0b\u7ee7\u7eed\u53ef\u7528',
    ],
    upstream: <String>[
      '\u8ddf\u968f\u4e0a\u6e38\u5206\u652f\u7b56\u7565\uff1aAlpine rootfs \u4e0d\u518d\u9489\u5c0f\u7248\u672c\uff0c\u81ea\u52a8\u8ddf\u968f\u5206\u652f\u6700\u65b0\u8865\u4e01',
      '\u5408\u5e76\u4e0a\u6e38 cb044f70\uff1a\u5de5\u4f5c\u533a\u8bbe\u7f6e\u540c\u6b65\u3001Windows \u89c6\u9891\u8282\u594f\u4f18\u5316\u3001Android UI \u91c7\u96c6\u7c7b\u578b\u4fee\u6b63',
    ],
  ),
  (
    version: '2.0.0-yang0.0.5',
    date: '2026-12-01',
    fork: <String>[
      '\u66f4\u65b0\u5b89\u88c5\u6539\u4e3a\u9759\u9ed8\u5b8c\u6210\uff1aroot / Shizuku \u901a\u9053\u76f4\u63a5\u88c5\uff0c\u4e0d\u518d\u8df3\u8f6c\u7cfb\u7edf\u5b89\u88c5\u5668',
      '\u9759\u9ed8\u5b89\u88c5\u540e\u81ea\u52a8\u91cd\u542f\u5e94\u7528\uff0c\u65b0\u7248\u672c\u7acb\u5373\u751f\u6548',
      '\u300c\u5b89\u88c5\u5f00\u7bb1\u8bed\u97f3\u300d\u6539\u4e3a\u5e42\u7b49\uff1a\u5df2\u6709\u79bb\u7ebf\u8bed\u97f3\u65f6\u76f4\u63a5\u590d\u7528\u5e76\u8bbe\u4e3a\u5f53\u524d\uff0c\u4e0d\u518d\u62a5 tts voice already exists',
    ],
    upstream: const <String>[],
  ),
  (
    version: '2.0.0-yang0.0.4',
    date: '2026-12-01',
    fork: <String>[
      '\u6b63\u5f0f\u542f\u7528\u4ed3\u5e93\u81ea\u52a8\u53d1\u5e03 Release\uff0c\u5e94\u7528\u5185\u5168\u91cf\u66f4\u65b0\u53ef\u7528',
    ],
    upstream: <String>[
      '\u5e76\u5165\u4e0a\u6e38 16 \u6761\u63d0\u4ea4\uff08148 \u4e2a\u6587\u4ef6\uff09',
      '\u6d4f\u89c8\u5668\u8fdc\u7a0b\u5408\u6210\u5e27\u6309\u89c2\u770b\u65b9\u4fe1\u8d37\u6d41\u5f0f\u4f20\u8f93',
      '\u89e3\u9664\u5bf9\u8bdd\u56fa\u5b9a 100 \u8f6e\u4e0a\u9650',
      '\u4fee\u590d\u8bbe\u7f6e\u9875\u9500\u6bc1\u540e STT \u4f9b\u5e94\u5546\u7f16\u8f91\u4e22\u5931',
      '\u652f\u6301\u5b8c\u6574\u7684 LaTeX \u5b57\u4f53\u4e0e\u5c3a\u5bf8\u6392\u7248',
    ],
  ),
  (
    version: '2.0.0-yang0.0.3',
    date: '2026-12-01',
    fork: <String>[
      '\u4fdd\u7559\u672c\u5730\u4fee\u590d\uff1a\u68c0\u67e5\u66f4\u65b0\u9047\u5230\u975e\u8bed\u4e49\u5316 Release \u6807\u7b7e\u65f6\u8df3\u8fc7\u800c\u4e0d\u4e2d\u65ad',
    ],
    upstream: <String>[
      '\u4e0a\u6e38\u589e\u52a0\u63d2\u4ef6 provider \u914d\u989d\u7a97\u53e3\u3001\u5305 logo \u4e0e\u7b7e\u5230\u94a9\u5b50',
      '\u4e0a\u6e38\u65b0\u589e provider \u8d26\u53f7\u6c60\u4e0e\u7edf\u4e00\u7684\u6a21\u578b\u76ee\u5f55 / ToolPkg \u8bbe\u7f6e',
      '\u7f51\u5173\u63a7\u5236\u7aef\u6309\u8eab\u4efd\u9694\u79bb\u5e76\u6821\u9a8c\u5ba2\u6237\u7aef\u8eab\u4efd',
      '\u684c\u9762\u7aef\u4e0e\u7ed1\u5b9a CLI \u5171\u4eab Core \u8fd0\u884c\u65f6\uff0c\u4fee\u590d macOS \u6253\u5305\u4e0e Apple \u89c6\u9891\u89e3\u7801',
    ],
  ),
  (
    version: '2.0.0-yang0.0.2',
    date: '2026-11-30',
    fork: <String>[
      '\u54c1\u724c\u724c\u53bb\u6389\u6d41\u5149\u52a8\u753b\uff0c\u6539\u4e3a\u9759\u6001\u6e10\u53d8\u8fb9\u6846\uff0c\u73af\u4e0b\u65b9\u7a7a\u767d\u4e00\u5e76\u6d88\u9664',
    ],
    upstream: <String>[
      '\u5e76\u5165\u4e0a\u6e38 2060\uff088 \u6761\u63d0\u4ea4\uff09',
      '\u7ec8\u7aef\u53d1\u884c\u7248\u7ba1\u7406\uff1a\u53ef\u5b89\u88c5/\u5207\u6362\u591a\u5957 Linux \u53d1\u884c\u7248',
      '\u65e0\u9700 Shizuku \u5373\u53ef\u542f\u52a8\u63d0\u6743\u7ec8\u7aef\uff0c\u5e76\u4fee\u590d\u5d4c\u5165\u5f0f shell \u6362\u884c\u7b26',
      'V8 \u6539\u7528\u4f9d\u8d56 release \u7684\u9a8c\u8bc1\u8fc7\u9884\u7f16\u8bd1\u4ea7\u7269\uff0c\u6784\u5efa\u66f4\u5feb',
    ],
  ),
  (
    version: '2.0.0-yang0.0.1',
    date: '2026-11-30',
    fork: <String>[
      '\u65b0\u589e KAIYANG \u54c1\u724c\u6807\u8bc6\u4e0e\u5173\u4e8e\u9875\u91cd\u65b0\u8bbe\u8ba1',
      'OTA \u66f4\u65b0\u6307\u5411\u81ea\u5df1\u7684\u4ed3\u5e93\uff0c\u4e0d\u518d\u63a5\u6536\u5b98\u65b9\u66f4\u65b0',
      '\u4fee\u590d\u5de5\u5177\u53c2\u6570\u9762\u677f\u663e\u793a HTML \u5b9e\u4f53\uff08quot / apos\uff09\u7684\u95ee\u9898',
      '\u7248\u672c\u540e\u7f00\u6539\u4e3a yang0.0.x\uff0c\u4e0e\u5b98\u65b9\u7248\u672c\u533a\u5206',
    ],
    upstream: <String>[
      '\u5e76\u5165\u4e0a\u6e38 26 \u6761\u63d0\u4ea4\uff08\u5de5\u4f5c\u533a\u8bbe\u5907\u754c\u9762 + \u6301\u7eed\u89c6\u9891\u6d41\uff09',
    ],
  ),
];


/// Standalone version history page, opened from the about screen.
class KaiyangChangelogScreen extends StatelessWidget {
  const KaiyangChangelogScreen({super.key});

  /// Builds the full history behind a single about-page entry.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('\u66f4\u65b0\u65e5\u5fd7')),
      body: SafeArea(
        child: Scrollbar(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: const <Widget>[KaiyangChangelogList()],
          ),
        ),
      ),
    );
  }
}

/// Renders every entry as a collapsible row; reused by the standalone page.
class KaiyangChangelogList extends StatefulWidget {
  const KaiyangChangelogList({super.key});

  @override
  State<KaiyangChangelogList> createState() => _KaiyangChangelogListState();
}

class _KaiyangChangelogListState extends State<KaiyangChangelogList> {
  /// Entries currently unfolded. The newest one starts open.
  final Set<int> _expanded = <int>{0};

  void _toggle(int index) {
    setState(() {
      if (!_expanded.remove(index)) {
        _expanded.add(index);
      }
    });
  }

  String _summary(int forkCount, int upCount) {
    if (forkCount > 0 && upCount > 0) {
      return '本 fork $forkCount · 官方 $upCount';
    }
    if (forkCount > 0) return '本 fork $forkCount 项';
    if (upCount > 0) return '官方 $upCount 项';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (var i = 0; i < kaiyangChangelogEntries.length; i++)
          _buildEntry(i, colorScheme, textTheme),
      ],
    );
  }

  Widget _buildEntry(
    int index,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final entry = kaiyangChangelogEntries[index];
    final open = _expanded.contains(index);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => _toggle(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: Row(
                children: <Widget>[
                  Icon(
                    open
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_right_rounded,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      entry.version,
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    entry.date,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _summary(entry.fork.length, entry.upstream.length),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (open) ...<Widget>[
            if (entry.fork.isNotEmpty)
              _bucket(
                label: '\u672c fork \u6539\u52a8',
                items: entry.fork,
                tint: colorScheme.primary,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            if (entry.upstream.isNotEmpty)
              _bucket(
                label: '\u5b98\u65b9\u4e0a\u6e38',
                items: entry.upstream,
                tint: colorScheme.tertiary,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _bucket({
    required String label,
    required List<String> items,
    required Color tint,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 22, top: 2, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: tint,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(item, style: textTheme.bodySmall),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
