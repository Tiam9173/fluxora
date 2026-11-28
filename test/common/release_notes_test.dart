import 'package:fluxora/common/request.dart';
import 'package:fluxora/common/utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('release notes keep changelog content and omit download sections', () {
    const atomContent = '''
&lt;h2&gt;更新日志&lt;/h2&gt;
&lt;ul&gt;
  &lt;li&gt;修复策略组切换后的状态同步&lt;/li&gt;
  &lt;li&gt;Download list rendering is now more reliable&lt;/li&gt;
&lt;/ul&gt;
&lt;h2&gt;下载与反馈&lt;/h2&gt;
&lt;p&gt;Windows and Android package links&lt;/p&gt;
''';

    final body = Request.releaseNotesFromHtml(atomContent);
    final notes = utils.parseReleaseBody(body);

    expect(notes, [
      '## 更新日志',
      '• 修复策略组切换后的状态同步',
      '• Download list rendering is now more reliable',
    ]);
    expect(notes.join('\n'), isNot(contains('package links')));
  });
}
