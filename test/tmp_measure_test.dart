import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Tajawal')
      ..addFont(rootBundle.load('assets/font/Tajawal-Regular.ttf'));
    await loader.load();
  });

  testWidgets('measure', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 920));
    late MediaQueryData data;
    late double sw;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MaterialApp(
          theme: ThemeData(fontFamily: 'Tajawal'),
          home: Builder(
            builder: (context) {
              data = MediaQuery.of(context);
              sw = ScreenUtil().scaleWidth;
              return const Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 174,
                    child: Text(
                      'Knowledge Base',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14.5),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // ignore: avoid_print
    print(
      'SIZE=${data.size} TEXTSCALE=${data.textScaler.scale(10)} SCALEW=$sw',
    );
    // ignore: avoid_print
    print('TEXTSIZE=${tester.getSize(find.byType(Text))}');
  });
}
