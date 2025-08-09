import 'package:mangayomi/bridge_lib.dart';

class Q1N extends MProvider {
  Q1N({required this.source});

  MSource source;

  final Client client = Client(source);

  @override
  String get baseUrl => source.baseUrl;

  @override
  Map<String, String> get headers => {
        "Referer": baseUrl,
        "Accept-Language": "pt-BR,pt;q=0.9,en-US;q=0.8,en;q=0.7"
      };

  @override
  Future<MPages> getPopular(int page) async {
    final res =
        (await client.get(Uri.parse("$baseUrl/animes/page/$page"))).body;
    final document = parseHtml(res);
    final elements = document.select("div.b_flex > div.item");
    List<MManga> animeList = [];
    for (var element in elements) {
      var anime = MManga();
      anime.name = element.selectFirst("div.data > h3 > a").text;
      anime.link =
          getUrlWithoutDomain(element.selectFirst("a").attr("href"));
      anime.imageUrl = element.selectFirst("img").attr("src");
      animeList.add(anime);
    }
    final hasNextPage = document.select("a.next.page-numbers").isNotEmpty;
    return MPages(animeList, hasNextPage);
  }

  @override
  Future<MPages> getLatestUpdates(int page) async {
    final res =
        (await client.get(Uri.parse("$baseUrl/episodio/page/$page"))).body;
    final document = parseHtml(res);
    final elements = document.select("div.b_flex > div.item");
    List<MManga> animeList = [];
    for (var element in elements) {
      var anime = MManga();
      anime.name = element.selectFirst("div.data > h3 > a").text;
      anime.link =
          getUrlWithoutDomain(element.selectFirst("a").attr("href"));
      anime.imageUrl = element.selectFirst("img").attr("src");
      animeList.add(anime);
    }
    final hasNextPage = document.select("a.next.page-numbers").isNotEmpty;
    return MPages(animeList, hasNextPage);
  }

  @override
  Future<MPages> search(String query, int page, FilterList filterList) async {
    final res = (await client.get(Uri.parse("$baseUrl/?s=$query"))).body;
    final document = parseHtml(res);
    final elements = document.select("div.result-item");
    List<MManga> animeList = [];
    for (var element in elements) {
      var anime = MManga();
      anime.name = element.selectFirst("div.details > h3 > a").text;
      anime.link =
          getUrlWithoutDomain(element.selectFirst("div.details > h3 > a").attr("href"));
      anime.imageUrl = element.selectFirst("img").attr("src");
      animeList.add(anime);
    }
    return MPages(animeList, false);
  }

  @override
  Future<MManga> getDetail(String url) async {
    final res = (await client.get(Uri.parse("$baseUrl$url"))).body;
    final document = parseHtml(res);
    MManga anime = MManga();
    anime.name = document.selectFirst("h1.title").text;
    anime.imageUrl = document.selectFirst("div.poster img").attr("src");
    anime.description = document.selectFirst("div.sinopse").text;
    anime.genre =
        document.select("div.genres a").map((e) => e.text).toList();
    final dataElements = document.select("div.s-item");
    for (var element in dataElements) {
      if (element.text.contains("Status")) {
        final statusValue = element.selectFirst("span").text;
        if (statusValue.contains("Em Lançamento")) {
          anime.status = 0;
        } else if (statusValue.contains("Completo")) {
          anime.status = 1;
        } else {
          anime.status = 0;
        }
        break;
      }
    }

    final episodeElements = document.select("ul.episodios li a");
    List<MChapter> episodeList = [];
    for (var element in episodeElements) {
      MChapter episode = MChapter();
      episode.name = element.text;
      episode.url = getUrlWithoutDomain(element.attr("href"));
      episodeList.add(episode);
    }
    anime.chapters = episodeList.reversed.toList();
    return anime;
  }

  @override
  Future<List<MVideo>> getVideoList(String url) async {
    final res = (await client.get(Uri.parse("$baseUrl$url"))).body;
    final document = parseHtml(res);
    final List<MVideo> videoList = [];

    final mainUrl = document.selectFirst("iframe")?.attr("data-src");
    if (mainUrl != null && mainUrl.isNotEmpty) {
      final video = MVideo();
      video.url = mainUrl;
      video.quality = "Principal";
      videoList.add(video);
    }

    final servers = document.select("div.video-options span.server-item");
    for (var element in servers) {
      final serverUrl = element.attr("data-src");
      if (serverUrl.isNotEmpty) {
        final video = MVideo();
        video.url = serverUrl;
        video.quality = element.text;
        videoList.add(video);
      }
    }
    return videoList;
  }
}

Q1N main(MSource source) {
  return Q1N(source: source);
}
