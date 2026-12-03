import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorage.webStorageDirectory
        : await getApplicationDocumentsDirectory(),
  );

  runApp(const FoodOrderingApp());
}
// TODO: fix delivery address while checkout

// tree "C:\Users\Asif Computer\Documents\flutter projects\food_delivery_app\lib" /F /A > "%USERPROFILE%\Desktop\folder_structure.txt"