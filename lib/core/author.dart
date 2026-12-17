/// 作者宣传信息：应用内「关于作者」会读取这里的配置。
/// 想更新展示内容，只改这个文件即可（改完重新构建）。
library;

class AuthorLink {
  final String label;
  final String url;
  final String note;

  const AuthorLink(this.label, this.url, {this.note = ''});

  String get domain {
    final host = Uri.tryParse(url)?.host ?? '';
    return host.startsWith('www.') ? host.substring(4) : host;
  }
}

class AuthorContact {
  final String label;
  final String value;
  final bool copyable;

  const AuthorContact(this.label, this.value, {this.copyable = true});
}

class AuthorProfile {
  /// 昵称 / 名字
  final String name;

  /// 一句话介绍，如：独立开发者 · 做提高效率的小工具
  final String tagline;

  /// 两三句自我介绍，告诉别人你是谁、在做什么
  final String bio;

  /// 主推链接：大按钮样式，适合放个人主页 / 公众号文章 / 作品集
  final AuthorLink? primary;

  /// 其他站点或作品
  final List<AuthorLink> links;

  /// 联系方式（邮箱、微信号、公众号等）。只放愿意公开的信息
  final List<AuthorContact> contacts;

  /// 可选：二维码图片资源路径，如 'assets/author_qr.png'
  /// 使用前需在 pubspec.yaml 的 flutter.assets 里登记该文件
  final String? qrAsset;

  const AuthorProfile({
    required this.name,
    required this.tagline,
    required this.bio,
    this.primary,
    this.links = const [],
    this.contacts = const [],
    this.qrAsset,
  });

  String get initial => name.isEmpty ? 'T' : name.substring(0, 1).toUpperCase();
}

/// ★ 在这里改你的宣传信息 ★
const kAuthor = AuthorProfile(
  name: '北漂小码哥',
  tagline: '独立开发者 · AI 工具与效率软件',
  bio: '你好，我是北漂小码哥，一名独立开发者，平时写 Flutter 和 Node 小工具，也在折腾 AI。'
      'TrendHub 是我做的小作品，欢迎到我的个人网站逛逛，或者加微信聊聊。',
  primary: AuthorLink('访问我的个人网站', 'https://honghe.cool', note: 'honghe.cool · 作品与文章'),
  links: [
    AuthorLink('AI 订阅站', 'https://shop.honghe.cool', note: 'AI 工具订阅与服务'),
    AuthorLink('GitHub', 'https://github.com/dongweiq', note: '代码与开源作品'),
    AuthorLink('DocVault · 证件与材料档案管家', 'https://github.com/dongweiq/doc-vault', note: '离线证件 / 密码 / 材料包管理'),
  ],
  contacts: [
    AuthorContact('个人微信', 'dongweiqqq'),
    AuthorContact('微信公众号', '北漂小码哥'),
    AuthorContact('视频号', '小码哥北漂'),
  ],
  // 有微信二维码图片后可放到 assets/author_qr.png，在 pubspec.yaml 里登记，再打开下面一行：
  // qrAsset: 'assets/author_qr.png',
);
