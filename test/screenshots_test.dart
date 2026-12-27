/// This file contains the tests that take screenshots of the app.
///
/// Run it with `flutter test --update-goldens` to generate the screenshots
/// or `flutter test` to compare the screenshots to the golden files.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
import 'package:material_ui/material_ui.dart';

import 'test_cases/tc_00_recipe_item_page.dart';
import 'test_cases/tc_01_home_page.dart';
import 'test_cases/tc_02_library_page.dart';
import 'test_cases/tc_03_recipe_editor_page.dart';
import 'test_cases/tc_04_settings_account_diet_page.dart';
import 'test_cases/tc_05_settings_app_theme_page.dart';
import 'test_cases/tc_06_import_page.dart';
import 'test_cases/tc_07_import_item_page.dart';
import 'test_cases/tc_08_export_page.dart';
import 'test_cases/tc_09_export_item_page.dart';
import 'test_cases/tc_10_search_page.dart';
import 'test_cases/tc_11_auth_page.dart';
import 'test_cases/tc_12_recipe_guided_cooking.dart';
import 'utils/disk_asset_bundle.dart';

void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final assets = await DiskAssetBundle.loadFromPath('test/_resources/');

  // Otherwise the first screenshot of a run is laid out with the wrong font
  await loadAppFonts();

  group('Screenshot ENG:', () {
    const locale = Locale('en');
    TC00RecipeItemPage(locale: locale, assets: assets).run();
    TC01HomePage(locale: locale, assets: assets).run();
    TC02LibraryPage(locale: locale, assets: assets).run();
    TC03RecipeEditorPage(locale: locale, assets: assets).run();
    TC04SettingsAccountDietPage(locale: locale, assets: assets).run();
    TC05SettingsAppThemePage(locale: locale, assets: assets).run();
    TC06ImportPage(locale: locale, assets: assets).run();
    TC07ImportItemPage(locale: locale, assets: assets).run();
    TC08ExportPage(locale: locale, assets: assets).run();
    TC09ExportItemPage(locale: locale, assets: assets).run();
    TC10SearchPage(locale: locale, assets: assets).run();
    TC11AuthPage(locale: locale, assets: assets).run();
    TC12RecipeGuidedCooking(locale: locale, assets: assets).run();
  });

  group('Screenshot DE:', () {
    const locale = Locale('de');
    TC00RecipeItemPage(locale: locale, assets: assets).run();
    TC01HomePage(locale: locale, assets: assets).run();
    TC02LibraryPage(locale: locale, assets: assets).run();
    TC03RecipeEditorPage(locale: locale, assets: assets).run();
    TC04SettingsAccountDietPage(locale: locale, assets: assets).run();
    TC05SettingsAppThemePage(locale: locale, assets: assets).run();
    TC06ImportPage(locale: locale, assets: assets).run();
    TC07ImportItemPage(locale: locale, assets: assets).run();
    TC08ExportPage(locale: locale, assets: assets).run();
    TC09ExportItemPage(locale: locale, assets: assets).run();
    TC10SearchPage(locale: locale, assets: assets).run();
    TC11AuthPage(locale: locale, assets: assets).run();
    TC12RecipeGuidedCooking(locale: locale, assets: assets).run();
  });
}
