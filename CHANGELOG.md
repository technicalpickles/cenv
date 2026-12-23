# Changelog

## [0.4.2](https://github.com/technicalpickles/cenv/compare/v0.4.1...v0.4.2) (2026-12-22)


### Bug Fixes

* print help for claude, run and exec instead of reading --help as an env name ([#27](https://github.com/technicalpickles/cenv/issues/27)) ([df69e9b](https://github.com/technicalpickles/cenv/commit/df69e9b6cd0245c5fe23e895371fc4d004915e57))

## [0.4.1](https://github.com/technicalpickles/cenv/compare/v0.4.0...v0.4.1) (2026-10-28)


### Bug Fixes

* accept ANTHROPIC_AUTH_TOKEN and ANTHROPIC_API_KEY as auth ([#23](https://github.com/technicalpickles/cenv/issues/23)) ([1b460f0](https://github.com/technicalpickles/cenv/commit/1b460f061f54d03354d1ed5468a36d8ecdb15fe4))

## [0.4.0](https://github.com/technicalpickles/cenv/compare/v0.3.0...v0.4.0) (2026-10-23)


### Features

* cenv login runs claude auth login, with CENV_LOGIN_FLAGS setting the default flags ([#20](https://github.com/technicalpickles/cenv/issues/20)) ([3fb5a70](https://github.com/technicalpickles/cenv/commit/3fb5a70994987e313cd07d374a29c9669d01e268))


### Bug Fixes

* allow /login past auth pre-flight and use a real TTY check ([#19](https://github.com/technicalpickles/cenv/issues/19)) ([194806e](https://github.com/technicalpickles/cenv/commit/194806eb493e5dd39daaa44bae8116632fffa006))

## [0.3.0](https://github.com/technicalpickles/cenv/compare/v0.2.0...v0.3.0) (2026-09-24)


### Features

* add cenv auth refresh to keep env logins warm ([#17](https://github.com/technicalpickles/cenv/issues/17)) ([a6c6655](https://github.com/technicalpickles/cenv/commit/a6c6655617143e02b641f9cb9e6f9deb965c389a)), closes [#14](https://github.com/technicalpickles/cenv/issues/14)
* add cenv auth status with --live check ([#15](https://github.com/technicalpickles/cenv/issues/15)) ([82b2eec](https://github.com/technicalpickles/cenv/commit/82b2eec8bdba23160bc27ad8e070b94465690513)), closes [#14](https://github.com/technicalpickles/cenv/issues/14)

## [0.2.0](https://github.com/technicalpickles/cenv/compare/v0.1.0...v0.2.0) (2026-07-02)


### Features

* **auth:** add auth detection package ([75ae193](https://github.com/technicalpickles/cenv/commit/75ae193ad3335f290dc2a13ce16b7123ad3d70fd))
* **bootstrap:** add bootstrap package for env initialization ([f25ff05](https://github.com/technicalpickles/cenv/commit/f25ff053ab619f1d259f86cfbce119402be8f92e))
* **cli:** add auth create and auth list subcommands ([53b4cad](https://github.com/technicalpickles/cenv/commit/53b4cade99858043ca433dd5a2282d68f8f1f5d8))
* **cli:** add settings subcommands (show, get, merge) ([bb521d0](https://github.com/technicalpickles/cenv/commit/bb521d070f2bef57264fe23447d06eb4af145cc5))
* **cmd:** add 'cenv login' for interactive OAuth auth ([2361490](https://github.com/technicalpickles/cenv/commit/23614907b23d6ac9b183dab9e90b7ac009214c87))
* **cmd:** add create, list, remove, path commands ([4dfb5d6](https://github.com/technicalpickles/cenv/commit/4dfb5d69f385255ae3be1a17b0b14998ebb9c21b))
* **cmd:** add isTerminal helper ([4fd21b7](https://github.com/technicalpickles/cenv/commit/4fd21b744a611774b26571970d6f4b36c4e58a26))
* **cmd:** add run command to launch Claude in an isolated environment ([cde6074](https://github.com/technicalpickles/cenv/commit/cde60741d73e8703ce19c97a58389839cb1f1a49))
* **cmd:** point OAuth users at cenv login on create ([d5cc99a](https://github.com/technicalpickles/cenv/commit/d5cc99a89827cb9ff7771d05f4a4692650d0870a))
* **cmd:** pre-flight auth detection in cenv run ([1a363c0](https://github.com/technicalpickles/cenv/commit/1a363c07ed5cd336dc2f4d63b66eaa81a8fb76ec))
* **cmd:** refuse 'auth create' for OAuth users ([3fa07fd](https://github.com/technicalpickles/cenv/commit/3fa07fd6fa2a4328e56212a2449ba1620ccb3a66))
* **env:** add internal/env package with core CRUD operations ([4f9e208](https://github.com/technicalpickles/cenv/commit/4f9e208f7a47640325c770fceb38f8c90a862308))
* polish pass for programmatic callers (gt-z80p) ([4d2c417](https://github.com/technicalpickles/cenv/commit/4d2c4173046d989e7d3157381e48904285ba5ea1))
* project scaffolding with cobra root command ([976972a](https://github.com/technicalpickles/cenv/commit/976972a19dacfba40be76c766b302ad50c955387))
* **settings:** add DeepMerge for recursive map merging ([79a4896](https://github.com/technicalpickles/cenv/commit/79a4896bd4eeac7b9002df27bb192ae4184e1818))
* **settings:** add GetByDotPath for dot-separated key traversal ([d6a6aaa](https://github.com/technicalpickles/cenv/commit/d6a6aaa2b8f4393ebf6000d674cb93f48c3b72d0))
* **settings:** add JSON detection and settings file operations ([eb4c10c](https://github.com/technicalpickles/cenv/commit/eb4c10ce0abf50e7b7a7eee0630483aa7f3e5ec1))


### Bug Fixes

* **auth:** handle object-shaped oauthAccount (gt-5zn7) ([c3abfbf](https://github.com/technicalpickles/cenv/commit/c3abfbfead4da4a3c780a142f4aee698eb26b77e))
* **cmd:** hasOAuth accepts object-shaped oauthAccount ([08fb9b4](https://github.com/technicalpickles/cenv/commit/08fb9b4734473f5b410e31b0297c926103aae603))
