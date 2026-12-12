import 'dart:async';

class Event {
  const Event();
}

class CustomEvent extends Event {
  final dynamic detail;
  CustomEvent(String type, {this.detail});
}

class MessageEvent extends Event {
  final dynamic data;
  MessageEvent({this.data});
}

class ProgressEvent extends Event {
  final bool lengthComputable;
  final int? loaded;
  final int? total;
  ProgressEvent({this.lengthComputable = false, this.loaded, this.total});
}

class WebElementStyle {
  String display = '';
  String width = '';
  String height = '';
  String objectFit = '';
  String backgroundColor = '';
  String border = '';
  String borderRadius = '';
  String overflow = '';
  String position = '';
  String top = '';
  String left = '';
  String opacity = '';
  String zIndex = '';
  String pointerEvents = '';
  String transition = '';
}

class Element {
  String id = '';
  final WebElementStyle style = WebElementStyle();
  final List<Element> children = [];
  void setAttribute(String name, String value) {}
  void removeAttribute(String name) {}
  void remove() {}
  void append(Element child) {}
  Stream<Event> get onChange => const Stream<Event>.empty();
  Stream<Event> get onError => const Stream<Event>.empty();
  Stream<Event> get onLoad => const Stream<Event>.empty();
  Stream<Event> get onEnded => const Stream<Event>.empty();
  Stream<Event> get onTimeUpdate => const Stream<Event>.empty();
  Stream<Event> get onLoadedMetadata => const Stream<Event>.empty();
  Stream<Event> get onPlay => const Stream<Event>.empty();
  Stream<Event> get onPause => const Stream<Event>.empty();
  Stream<Event> get onCanPlay => const Stream<Event>.empty();
}

class DivElement extends Element {}

class IFrameElement extends Element {
  String src = '';
  String allow = '';
}

class File {
  final String name = '';
  final int size = 0;
  final String type = '';
}

class FileReader {
  dynamic result;
  Stream<ProgressEvent> get onLoadEnd => const Stream<ProgressEvent>.empty();
  Stream<ProgressEvent> get onError => const Stream<ProgressEvent>.empty();
  void readAsDataUrl(File file) {}
  void readAsArrayBuffer(File file) {}
}

class FileUploadInputElement extends Element {
  String accept = '';
  List<File>? files;
  void click() {}
}

class FormData {
  void append(String name, dynamic value, [String? filename]) {}
  void appendBlob(String name, dynamic value, [String? filename]) {}
}

class VideoElement extends Element {
  String src = '';
  String preload = '';
  String poster = '';
  bool autoplay = false;
  bool muted = false;
  bool loop = false;
  bool controls = false;
  double currentTime = 0.0;
  double duration = 0.0;
  double playbackRate = 1.0;
  double volume = 1.0;
  bool paused = true;
  Future<void> play() async {}
  void pause() {}
  void load() {}
  void requestFullscreen() {}
}

class AudioElement extends Element {
  String src = '';
  String preload = '';
  double currentTime = 0.0;
  double duration = 0.0;
  double playbackRate = 1.0;
  bool paused = true;
  AudioElement([this.src = '']);
  Future<void> play() async {}
  void pause() {}
}

class EventSource {
  EventSource(String url);
  Stream<Event> get onOpen => const Stream<Event>.empty();
  Stream<MessageEvent> get onMessage => const Stream<MessageEvent>.empty();
  Stream<Event> get onError => const Stream<Event>.empty();
  void close() {}
}

class HttpRequestUpload {
  Stream<ProgressEvent> get onProgress => const Stream<ProgressEvent>.empty();
}

class HttpRequest {
  int? status;
  String? responseText;
  final HttpRequestUpload upload = HttpRequestUpload();
  Stream<ProgressEvent> get onLoad => const Stream<ProgressEvent>.empty();
  Stream<ProgressEvent> get onLoadEnd => const Stream<ProgressEvent>.empty();
  Stream<ProgressEvent> get onError => const Stream<ProgressEvent>.empty();
  void open(String method, String url) {}
  void setRequestHeader(String name, String value) {}
  void send([dynamic body]) {}
  static Future<String> getString(String url) async => '';
}

class WebMediaQueryList {
  bool get matches => false;
}

class WebGeopositionCoords {
  num? get latitude => null;
  num? get longitude => null;
}

class WebGeoposition {
  WebGeopositionCoords? get coords => null;
}

class WebGeolocation {
  Future<WebGeoposition> getCurrentPosition() async => WebGeoposition();
}

class WebNavigator {
  String get userAgent => '';
  WebGeolocation get geolocation => WebGeolocation();
  bool? get standalone => false;
}

class WebLocation {
  String get origin => '';
  String get href => '';
  String get host => '';
}

class Notification {
  static bool get supported => false;
  static String? get permission => 'denied';
  static Future<String> requestPermission() async => 'denied';
  Notification(String title, {String? body, String? icon});
}

class WebWindowEvents {
  Stream<Event> operator [](String type) => const Stream<Event>.empty();
}

class WebWindow {
  final WebNavigator navigator = WebNavigator();
  final WebLocation location = WebLocation();
  final WebWindowEvents on = WebWindowEvents();
  Stream<Event> get onFocus => const Stream<Event>.empty();
  WebMediaQueryList matchMedia(String query) => WebMediaQueryList();
  void dispatchEvent(Event event) {}
  void open(String url, String name) {}
}

class WebDocument {
  Element? get body => null;
  Element? get fullscreenElement => null;
  Element? getElementById(String id) => null;
  void exitFullscreen() {}
}

final WebWindow window = WebWindow();
final WebDocument document = WebDocument();
