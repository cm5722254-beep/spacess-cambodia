class PlatformViewRegistryStub {
  void registerViewFactory(String viewType, dynamic Function(int viewId) factory) {}
}

final PlatformViewRegistryStub platformViewRegistry = PlatformViewRegistryStub();
