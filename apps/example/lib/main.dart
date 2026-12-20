import 'package:ap_common/ap_common.dart';
import 'package:ap_common_example/app.dart';
import 'package:ap_common_example/config/constants.dart';
import 'package:ap_common_plugin/ap_common_plugin.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerOneForAll();
  registerApCommonService();
  ApCommonPlugin.configure(appGroupId: 'group.me.rainvisitor.ap.common');
  await (PreferenceUtil.instance as ApPreferenceUtil)
      .init(key: Constants.key, iv: Constants.iv);
  ApIcon.code = PreferenceUtil.instance
      .getString(Constants.PREF_ICON_STYLE_CODE, ApIcon.outlined);
  runApp(const MyApp());
}
