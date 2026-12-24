enum DasNftOptions {
  full,
  collectionMetadata,
  none;

  DasNftOptions? get fallback {
    return switch (this) {
      full => collectionMetadata,
      collectionMetadata => none,
      none => null,
    };
  }
}
