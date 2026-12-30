# Changelog

All notable changes to this project will be documented in this file. Releases are
automated via [release-please](https://github.com/googleapis/release-please)
driven by [Conventional Commits](https://www.conventionalcommits.org/).

## [Unreleased]

## [0.1.8][v0.1.8] (2026-12-30)

### Features (0.1.8)

- **docs:** add consumption guide with skills and CI wiring documentation
  ([#9][issue-9])

## [0.1.7][v0.1.7] (2026-12-30)

### Bug Fixes (0.1.7)

- **configs:** populate all language configs with working defaults and fix
  broken ADR link ([#8][issue-8])

## [0.1.6][v0.1.6] (2026-12-25)

### Features (0.1.6)

- **skills:** add pr-author skill and enforce PR template in contract
  ([#2][issue-2]) ([3aff44f][commit-3aff44f])

### Bug Fixes (0.1.6)

- **pre-pr:** render PR evidence as a markdown table ([#3][issue-3])
  ([a27091d][commit-a27091d])

## [0.1.5][v0.1.5] (2026-12-25)

### Features (0.1.5)

- **bootstrap:** fix payload resolution and add consumer smoke test
  ([a0ef362][commit-a0ef362])
- **scripts:** mirror organized script groups at root and fix CI
  ([b35eddd][commit-b35eddd])

### Bug Fixes (0.1.5)

- **docs:** clean markdownlint issues and enforce lint fail-closed
  ([dd2201e][commit-dd2201e])
- **release:** preserve markdownlint MD001 exemption in generated CHANGELOG
  header ([e6f921c][commit-e6f921c])
- **scripts:** make gates fail-closed and pin all gate tools ([#1][issue-1])
  ([14dbf66][commit-14dbf66])
- **scripts:** scope docs lint to tracked markdown and make pstack CLI optional
  ([67190de][commit-67190de])
- **ssh:** correct allowed_signers to thisjustinf_signing key
  ([ef9f2c8][commit-ef9f2c8])

## [0.1.1][v0.1.1] (2026-12-24)

[v0.1.8]: https://github.com/thisjustinf/agent-standards/compare/v0.1.7...v0.1.8
[v0.1.7]: https://github.com/thisjustinf/agent-standards/compare/v0.1.6...v0.1.7
[v0.1.6]: https://github.com/thisjustinf/agent-standards/compare/v0.1.5...v0.1.6
[v0.1.5]: https://github.com/thisjustinf/agent-standards/compare/v0.1.4...v0.1.5
[v0.1.1]: https://github.com/thisjustinf/agent-standards/releases/tag/v0.1.1
[issue-1]: https://github.com/thisjustinf/agent-standards/issues/1
[issue-2]: https://github.com/thisjustinf/agent-standards/issues/2
[issue-3]: https://github.com/thisjustinf/agent-standards/issues/3
[issue-9]: https://github.com/thisjustinf/agent-standards/issues/9
[issue-8]: https://github.com/thisjustinf/agent-standards/issues/8
[commit-3aff44f]: https://github.com/thisjustinf/agent-standards/commit/3aff44fb2e5ef6c24a6ba7ce09b239650931a8784dd00d25fe0835b5253101d9
[commit-a27091d]: https://github.com/thisjustinf/agent-standards/commit/a27091dab9d521f4432877ad6ffcafd447e4a2f88ff8b145a856d54cb86e0ec2
[commit-a0ef362]: https://github.com/thisjustinf/agent-standards/commit/a0ef3624fff49d24fa5e91fc9903a2987cd7d30f9fefb5ee144e010a0baacbda
[commit-b35eddd]: https://github.com/thisjustinf/agent-standards/commit/b35edddf219de4e7f850af5b7ac4dc7b63820317bec20f9c78f3ec4472e0e4f9
[commit-dd2201e]: https://github.com/thisjustinf/agent-standards/commit/dd2201e200a6479f07e966cffcdb1a209e6ff2f0a66ea5d72784d1cbadbe32b4
[commit-e6f921c]: https://github.com/thisjustinf/agent-standards/commit/e6f921c808b59f524a249cb0f29544bffa47a8173d28746be44152cecbf3ab67
[commit-14dbf66]: https://github.com/thisjustinf/agent-standards/commit/14dbf66b5ce92e6a9c787182bbb232531c434de47c5ac300cc418112bf8079e8
[commit-67190de]: https://github.com/thisjustinf/agent-standards/commit/67190de2e1d35dd14402a2310784d660a7a93d8bf44152acbfd235877a69093c
[commit-ef9f2c8]: https://github.com/thisjustinf/agent-standards/commit/ef9f2c849a85f1613fce0f050c691c7e7b9c95baef080ffd6b7bac9e4d38439e
