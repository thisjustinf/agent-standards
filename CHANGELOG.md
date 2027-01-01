# Changelog

All notable changes to this project will be documented in this file. Releases are
automated via [release-please](https://github.com/googleapis/release-please)
driven by [Conventional Commits](https://www.conventionalcommits.org/).

## [0.3.0](https://github.com/thisjustinf/agent-standards/compare/v0.2.0...v0.3.0) (2027-01-01)


### Features

* **standards:** support polyglot consumer gates ([#21](https://github.com/thisjustinf/agent-standards/issues/21)) ([750d8bc](https://github.com/thisjustinf/agent-standards/commit/750d8bcd2d1acd8bbf0bd4102ab9bd13bfc4adc986f6549fc774c0adfbd330e3))

## [0.2.0](https://github.com/thisjustinf/agent-standards/compare/v0.1.8...v0.2.0) (2027-01-01)


### Features

* **bootstrap:** fix payload resolution and add consumer smoke test ([a76e5f5](https://github.com/thisjustinf/agent-standards/commit/a76e5f5aaaf70925232a8390ece4c0e91cda867a0c8f7951e1377f61f234f284))
* configure uv and uvx in mise.toml with proper tooling semantics ([ac8c3e0](https://github.com/thisjustinf/agent-standards/commit/ac8c3e0b89d3bc3e3491c8212c848db10332d77971d81cdb2b89a5edfe6d65ad))
* **governance:** replace grep/find with rg/fd across all scripts ([#14](https://github.com/thisjustinf/agent-standards/issues/14)) ([cff51ec](https://github.com/thisjustinf/agent-standards/commit/cff51ecf9a741d0bee7e50544e633d62671588c7baa534d280c35fb99ecd1d4e))
* **scripts:** mirror organized script groups at root and fix CI ([8ab12db](https://github.com/thisjustinf/agent-standards/commit/8ab12db0aecc9533f8c6c687adfd29407b7f44719db3d0a5dfed810160fc6a22))
* **skills:** add .agents/skills directory for better skill discoverability ([e5ba56f](https://github.com/thisjustinf/agent-standards/commit/e5ba56f0d67695f4a7c1fe995417d7f4d8d199c8fc5c7f0d97fb52c3ce71e69b))
* **skills:** add .agents/skills directory for better skill discoverability ([2b25359](https://github.com/thisjustinf/agent-standards/commit/2b25359edb5b1e2ceccc4a5d58fe4e97b043ab6d50c41507632906e9042abb88))
* **skills:** add pr-author skill and enforce PR template in contract ([#2](https://github.com/thisjustinf/agent-standards/issues/2)) ([98c3ec8](https://github.com/thisjustinf/agent-standards/commit/98c3ec86279c2b572d5966cc1741acbfb681a96c44e3e53526afd2b3514b0dc4))
* **vendor:** add vendor task for .standards payload distribution ([#12](https://github.com/thisjustinf/agent-standards/issues/12)) ([79a5e13](https://github.com/thisjustinf/agent-standards/commit/79a5e13bf65ab86a3774770776d6527fbcf422203b5ec308a52c4a603e6cc3b0))


### Bug Fixes

* **ci:** handle generated release pull requests ([#19](https://github.com/thisjustinf/agent-standards/issues/19)) ([d240a73](https://github.com/thisjustinf/agent-standards/commit/d240a731b19b65f4cf95e931c6d6dabe52412e526b830a8271bb96311392a078))
* **ci:** use actions/checkout@v4 with full history for release-please ([#15](https://github.com/thisjustinf/agent-standards/issues/15)) ([6bd6c21](https://github.com/thisjustinf/agent-standards/commit/6bd6c21fff457e5b59fb6ab93028a67c90a21d2932863f261387d68740fc76be))
* **ci:** use sha256-aware release checkout ([#17](https://github.com/thisjustinf/agent-standards/issues/17)) ([dab6f74](https://github.com/thisjustinf/agent-standards/commit/dab6f747375a1533bad9bcb73b28f1d3dd0c3ecaa8992b1fb7079e147993b3b8))
* **configs:** populate all 6 language configs with working defaults ([#8](https://github.com/thisjustinf/agent-standards/issues/8)) ([e67f4c5](https://github.com/thisjustinf/agent-standards/commit/e67f4c57d5a9077eb07343a0438fbd6291e8b5a679b3e446c631dd24e45048a3))
* **docs:** clean markdownlint issues and enforce lint fail-closed ([55631f3](https://github.com/thisjustinf/agent-standards/commit/55631f3a8ed5cfdab7988db417c741e5b673f0fc88aeefa06e50c8e6374c1048))
* **docs:** correct ADR link in CONTRIBUTING.md ([#7](https://github.com/thisjustinf/agent-standards/issues/7)) ([926d851](https://github.com/thisjustinf/agent-standards/commit/926d85151f2e62ad8eb017ea88db21fe35ffe6204e1b38801d2486fa42a74339))
* **docs:** exempt generated changelog from oxfmt ([#20](https://github.com/thisjustinf/agent-standards/issues/20)) ([bfde2c5](https://github.com/thisjustinf/agent-standards/commit/bfde2c51b8847232461c7cd0c7f698cc3a4dbddc0ff9e61b9ecc56e65879f285))
* **governance:** resolve shellcheck SC2189/SC2337 warnings for pipefail compatibility ([#13](https://github.com/thisjustinf/agent-standards/issues/13)) ([3acc6aa](https://github.com/thisjustinf/agent-standards/commit/3acc6aab3a8028bdb23808407773d0803a85751b9e5eee909d7b8c82fc4c4ee2))
* **pre-pr:** render PR evidence as a markdown table ([#3](https://github.com/thisjustinf/agent-standards/issues/3)) ([eaff007](https://github.com/thisjustinf/agent-standards/commit/eaff007871965043eb1055fe2fcf5925c11090d510b6b5c5a0558ec891a38bda))
* **release:** add full SHA to last-release-sha in manifest ([9e67a47](https://github.com/thisjustinf/agent-standards/commit/9e67a4755e9f23d9cef65ab409255596327cfc851a70fbc993c7e2da8380c596))
* **release:** correct manifest and config for bootstrap scenario ([7f6eea3](https://github.com/thisjustinf/agent-standards/commit/7f6eea36cdf0ae0f63cdbc56688c63c27938f31351ceec65a5513f694aab511f))
* **release:** normalize generated changelog for markdownlint ([#4](https://github.com/thisjustinf/agent-standards/issues/4)) ([48927a7](https://github.com/thisjustinf/agent-standards/commit/48927a702321c6bb343d5a5fc01af5e8a6b329759a202e028dcc092e51159dc1))
* **release:** preserve markdownlint MD001 exemption in generated CHANGELOG header ([14661b9](https://github.com/thisjustinf/agent-standards/commit/14661b9096bf625514b201fb651ff549412fb5a12dbef7ee7f5792be47eaa521))
* **release:** remove invalid bootstrap-sha from release-please config\n\n- Remove bootstrap-sha from release-please-config.json (was a short\n  SHA causing parse error)\n- Remove last-release-sha from .release-please-manifest.json ([4b78074](https://github.com/thisjustinf/agent-standards/commit/4b78074ffbfc2f0acb95e26a244063dc9be0bb6e79f952a2791077ce1a93fb9e))
* **scripts:** make gates fail-closed and pin all gate tools ([#1](https://github.com/thisjustinf/agent-standards/issues/1)) ([fb5fb15](https://github.com/thisjustinf/agent-standards/commit/fb5fb1561819a3ed80bcb891c663a2e2dbecc8ad082b16e06e594681b5c7bd3f))
* **scripts:** scope docs lint to tracked markdown and make pstack CLI optional ([efb70bd](https://github.com/thisjustinf/agent-standards/commit/efb70bd81ab96d1b92242c7f726c9cc015ba4159b75e955ec75fd58b39afe788))
* **ssh:** correct allowed_signers to thisjustinf_signing key ([c87fbbd](https://github.com/thisjustinf/agent-standards/commit/c87fbbd8bd914710aaf1a646ef6c9cda79568a178e596165440af1efa7c8babb))
* **test:** run shell regressions in test gate ([#16](https://github.com/thisjustinf/agent-standards/issues/16)) ([e1f89e6](https://github.com/thisjustinf/agent-standards/commit/e1f89e61330fdff75cdc8906dbb4cdd3426ea4d298a7eeb129ee255fb64dbabd))


### Documentation

* **adr:** 0009 - adopt BATS for shell test framework ([#11](https://github.com/thisjustinf/agent-standards/issues/11)) ([4d2aaac](https://github.com/thisjustinf/agent-standards/commit/4d2aaac596ccc8ee4d5d168fad69ada94a69c994866969233aa304073b5fb358))
* consolidate standards/ into .standards/ and unify task names ([#10](https://github.com/thisjustinf/agent-standards/issues/10)) ([3cfea64](https://github.com/thisjustinf/agent-standards/commit/3cfea640506430426c539d3039c02bae4c5c4f7a17a5d35273cca1a0258d0657))
* fix documentation drift against actual tree ([0b5103c](https://github.com/thisjustinf/agent-standards/commit/0b5103cbbb91294e48e99b55d888e9b2cd381583f22a44236e455bdb3bf55d2b))
* **github:** add CODEOWNERS, dependabot, SECURITY.md; update allowed_signers ([33d53ed](https://github.com/thisjustinf/agent-standards/commit/33d53ed0adcfb49d4cedec033c8e4c33fd1eaa6e9abbd8af577b2f5eb9b7b6b6))
* **payload:** align standards.toml version with upcoming v0.1.5 release ([0d6ba95](https://github.com/thisjustinf/agent-standards/commit/0d6ba955b6c9b014552c82ecf455223e653f91a4cfa3f0ff2acd5038b4428c9f))
* **payload:** align standards.toml version with upcoming v0.1.6 release ([4645216](https://github.com/thisjustinf/agent-standards/commit/4645216341cff793e1e42be567639db96bb1033b41f2fdab8008d54cd289f30c))


### Chores

* add ADRs 0000-0006 (template, trunk-based delivery, standards payload, fail-closed, language-neutral policy, antipattern rules) ([4832478](https://github.com/thisjustinf/agent-standards/commit/48324785215df02dbdc307be6843ff98ada9d8c0bc4a3bd556ba866686d3bfd3))
* Add frontmatter with disable_model_invocation to all 6 SKILL.md files + README.md ([76ac38c](https://github.com/thisjustinf/agent-standards/commit/76ac38c7defa8708b4b1e9ee74becf01480ca7c9b4d2b0675993483e09991115))
* add package.json with version 0.1.0 and standard-version devDependency\n\n- Initialize package.json for standard-version changelog tool\n- Version 0.1.0 matches repository baseline ([b54be57](https://github.com/thisjustinf/agent-standards/commit/b54be57d7dcd0e190b5d823fe43388d6656aa55557f60b420c0dad80107dd42e))
* add PR template and GitHub Actions workflow ([d38ee00](https://github.com/thisjustinf/agent-standards/commit/d38ee0060b0d129803812a1394b62fc462fd82f6c6ae93b59080e842cf588441))
* add release.sh script and release mise task for standard-version integration\n\n- scripts/release.sh: wrap standard-version for changelog + version bump + signed tag\n- mise.toml: added release task entrypoint\n- Provides mise run release command for CHANGELOG generation and SemVer bump\n- Opt-in tool: runs after pre-pr + pr:contract gates pass\n\nAlso ensures package.json has version field for standard-version ([7dd4555](https://github.com/thisjustinf/agent-standards/commit/7dd4555d4bde8d0b754d44dc3bc050ffff24e0604002b14c20deee3dd74422e2))
* add scripts to .standards/ payload for portfolio repo consumption\n\n- Copy 17 scripts from root scripts/ to .standards/scripts/\n- Update .standards/standards.toml to document script availability\n- Update .standards/task-pins.toml with task entrypoint descriptions\n- Portfolio repos consuming via .standards/ submodule now have access to all task entrypoints\n- Enables: mise run -SCRIPTS_DIR=.standards/scripts &lt;task&gt; or source .standards/scripts/&lt;task&gt;.sh ([a9a0a5a](https://github.com/thisjustinf/agent-standards/commit/a9a0a5aa48f580db0e38ed7fdae56a9568926a4d1cb363a2144ff465feefa1ad))
* add skills.sh script and skills mise task for pstack integration\n\n- scripts/skills.sh: install/verify foundation + pstack skills\n- mise.toml: added skills task entrypoint\n- Provides status/install/verify commands for agent skill integration ([51cc914](https://github.com/thisjustinf/agent-standards/commit/51cc9146523e463637f1471aa6eab6f4fbf44a7fb1b1ebde04771b2f05dceb64))
* Complete S1-S12 implementation - agent-standards foundation v0.1.0 ([1c0f920](https://github.com/thisjustinf/agent-standards/commit/1c0f9205186f8281ec0472de8c16a0ab0359089d087a68d10c48290b011ac1f9))
* **docs:** add oxfmt markdown formatting ([#6](https://github.com/thisjustinf/agent-standards/issues/6)) ([88369c9](https://github.com/thisjustinf/agent-standards/commit/88369c9e58c32b21bf5fd3b47b3ff706fdb7366cae6bc3d4c0aa0b2bdf05b6ae))
* final sync of scripts to .standards/ (17 scripts in organized directories + symlinks at root for mise compatibility)\n\n- 17 scripts organized into .standards/scripts/: bootstrap/, core/, docs/, governance/, infra/, skills/\n- Root scripts/ contains symlinks pointing to .standards/scripts/ for mise run compatibility\n- mise.toml, task-pins.toml, standards.toml updated to reference organized structure\n- Allmise tasks (pre-pr, verify, arch, guard, test, skills, release) work formise ([f5477d8](https://github.com/thisjustinf/agent-standards/commit/f5477d8e714fe6bfaa66ff17aef60010fd075b51897e95e3669a330b22ef8710))
* fix mise.toml format for themise compatibility\n\n- Changed mise.toml task format from {entrypoint, timeout} to simple strings\n- This matches current themise version (2026.12.16) expectations\n- All tasks run correctly via mise run &lt;task&gt;\n- Skills task added for pstack integration\n\nAlso ensure all 12 slices, 6 skills, 7 ADRs present ([591f1e0](https://github.com/thisjustinf/agent-standards/commit/591f1e026487c535d7110bfc581c5a4bcac5f892e3bee743723acc037da37ecc))
* **release:** 0.1.1 ([65d6149](https://github.com/thisjustinf/agent-standards/commit/65d614952f15533ba94a7addff666a4806ae6c71a6033b8b2ae293793a15be5e))
* **release:** 0.1.2 ([f48ca37](https://github.com/thisjustinf/agent-standards/commit/f48ca37a81f740787e77701fa0ae9d50674cb5954d9bd3ff10d5f9e55e49695b))
* **release:** 0.1.5 ([c8d6cda](https://github.com/thisjustinf/agent-standards/commit/c8d6cda51a8e719776036a220d7b89bcb9d0bc804c3cd2399c05c701f34bd833))
* **release:** 0.1.6 ([820b7fd](https://github.com/thisjustinf/agent-standards/commit/820b7fd9dbf740daa400adc99280ad82c5ab9454a4743c9988fb62aa1141a89d))
* **release:** bootstrap with 0.0.0 manifest and release-as 1.0.0 ([dbae551](https://github.com/thisjustinf/agent-standards/commit/dbae551fcf7c724b3c3daa548ff772c2ed9717301d7e219408aa3425d76d9e53))
* **release:** bump to 0.1.7 for config defaults + ADR link fix ([#9](https://github.com/thisjustinf/agent-standards/issues/9)) ([cde54b9](https://github.com/thisjustinf/agent-standards/commit/cde54b9b3a336254f87007585eac6b121897d9e331e9aa43d7b8778d5c13b3ea))
* **release:** migrate from standard-version to release-please ([bd0b953](https://github.com/thisjustinf/agent-standards/commit/bd0b953c392eef271339a1c2c4d322e9b504f8157e58e14b518b0d15e3e6ff17))
* **release:** set manifest to 1.0.0 for bootstrap ([20b819e](https://github.com/thisjustinf/agent-standards/commit/20b819ecd3f835d117b8d92af172d689ac7d87df828650a694f57ecd02aa5fff))
* **release:** simplify config and manifest for simple release type ([42528ce](https://github.com/thisjustinf/agent-standards/commit/42528cefdf77f2a5fdf2ec14406056ed2b58081165420f83bf6462b009f35711))
* replace 'high-demand roles' with 'various roles' ([3550a95](https://github.com/thisjustinf/agent-standards/commit/3550a9514cca4d9b7c657fcb4cce048d1f6a123b5d6d8662942b9bcfce44ac1f))
* replace 'various roles' with 'various contexts' ([8b50091](https://github.com/thisjustinf/agent-standards/commit/8b50091e9235657c51e36bc30720d786bd2402010b72dfe45e9f65f23882219d))
* S1 foundation skeleton with mise tasks, scripts, governance files ([bee2078](https://github.com/thisjustinf/agent-standards/commit/bee2078e79c0f8f0ea021b49c2621384fb12f343fb5d35041f9222b49773049f))
* sync .standards/scripts/ with root scripts/ (17 scripts) and update README.md with new feature summary\n\n- Added release.sh and verify-integration.sh to .standards/scripts/\n- Ensured 17 scripts in both root and .standards/scripts/\n- Updated README.md with feature summary (standard-version, skills, pstack) ([a00f70f](https://github.com/thisjustinf/agent-standards/commit/a00f70fe204a031c4d9e614739aef1bec07421a994fc087bee515f91bfc82be8))
* update README.md philosophy section with tooling summary\n\n- Added standard-version, skills/pstack, and mise run release to Philosophy overview\n- Keeps neutral language: 'various contexts' (no job-search signaling) ([93b0385](https://github.com/thisjustinf/agent-standards/commit/93b03852585d31d801a256fafff85cc9c47f35a37fb793ed7fc27b41b8e713b8))


### Refactoring

* **scripts:** use rust CLI tools and trim command output ([#5](https://github.com/thisjustinf/agent-standards/issues/5)) ([aa09ef2](https://github.com/thisjustinf/agent-standards/commit/aa09ef232dd3f687ef5428c951c15d43a9b399a031ac62917f6f0e3a178549c2))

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
