import '../../../../../model/source.dart';

Source get q1n => _q1n;
const _q1nVersion = "0.0.1";
const _q1nCodeUrl =
    "https://raw.githubusercontent.com/kodjodevf/mangayomi-extensions/\$branchName/dart/anime/src/pt/q1n/q1n.dart";
Source _q1n = Source(
    name: "Q1N",
    baseUrl: "https://q1n.net",
    lang: "pt-br",
    typeSource: "single",
    iconUrl:
        "https://q1n.net/wp-content/uploads/2023/09/cropped-BetterAnime-app-icon-32x32.png",
    sourceCodeUrl: _q1nCodeUrl,
    version: _q1nVersion,
    itemType: ItemType.anime);
