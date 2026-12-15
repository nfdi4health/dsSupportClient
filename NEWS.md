## [2.0.0](https://github.com/nfdi4health/dsSupportClient/compare/1.0.0...2.0.0) (2026-12-15)

### ⚠ BREAKING CHANGES

* two functions changed since 1.0.0 in ways that break existing calls:
  - `ds.wrapper()`: `ds_function` must be the function's name as a string, e.g. `"ds.class"`; passing the function itself stops with an error.
  - `ds.histAllVars()`: the histograms are written into the folder given by the new argument `path` (default `"histograms"` in the project folder) instead of `~/histograms`, and the working directory is no longer changed.

### Features

* add path argument to ds.histAllVars, use method in both histogram calls, never change the working directory ([6f119b1](https://github.com/nfdi4health/dsSupportClient/commit/6f119b195900a91016ddb5a75b3046715c51213b)), closes [#58](https://github.com/nfdi4health/dsSupportClient/issues/58)
* testing claude integration with github actions and federated identity setup ([41e58fa](https://github.com/nfdi4health/dsSupportClient/commit/41e58fa0aa54b0883fe7e83ec5a87e7a21abe0c9))

### Bug Fixes

* get DESCRIPTION and the package ready for CRAN ([715cd0a](https://github.com/nfdi4health/dsSupportClient/commit/715cd0a720ae8a6151462296bb0b922e4e4a2b81))
* only install DSLite and DSOpal in tests when missing ([8c5ee58](https://github.com/nfdi4health/dsSupportClient/commit/8c5ee58ca74095fc6388c7001152904299cb8f9d))
* other labels no longer cancel a running release chain ([c4bcbfb](https://github.com/nfdi4health/dsSupportClient/commit/c4bcbfbcfa1c070a968f69f6ba76fde2d6da010a))

### Continuous Integration

* switch on real releases ([98ae4be](https://github.com/nfdi4health/dsSupportClient/commit/98ae4bef7340c681afe28f5720a762c8d226ab7b))
